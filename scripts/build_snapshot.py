#!/usr/bin/env python3
"""Portable reference execution of the portal seed and five SQL views.
Uses SQLite for joins/aggregation and GDAL/GEOS for planar areas/distances.
PostGIS equivalents in sql/08–10; no live PostGIS server is required for preview.
"""
from pathlib import Path
import csv,sqlite3,json,re,datetime
from osgeo import ogr
ogr.UseExceptions()
root=Path(__file__).resolve().parents[1]
db=sqlite3.connect(':memory:'); db.row_factory=sqlite3.Row
db.executescript("""
CREATE TABLE water_management_unit(unit_id INTEGER PRIMARY KEY,unit_code TEXT);
CREATE TABLE agricultural_parcel(parcel_id INTEGER PRIMARY KEY,unit_id INTEGER,parcel_code TEXT,area_m2 REAL,geom TEXT);
CREATE TABLE satellite_acquisition(acquisition_id INTEGER PRIMARY KEY,product_id TEXT,acquisition_date TEXT);
CREATE TABLE environmental_observation(parcel_id INTEGER,acquisition_id INTEGER,eta_mm_day REAL,ndvi REAL,lst_c REAL,quality_flag TEXT,data_origin TEXT);
CREATE TABLE meteorological_station(station_code TEXT,geom TEXT);
CREATE TABLE irrigation_event(parcel_id INTEGER,event_date TEXT,water_volume_m3 REAL,data_origin TEXT);
""")
center=[499108.15,4074904.74]
point=ogr.Geometry(ogr.wkbPoint);point.AddPoint_2D(*center)
db.create_function('ST_Distance',2,lambda a,b:ogr.CreateGeometryFromJson(a).Distance(ogr.CreateGeometryFromJson(b)))
db.create_function('ST_DWithin',3,lambda a,b,r:ogr.CreateGeometryFromJson(a).Distance(ogr.CreateGeometryFromJson(b))<=r)
db.execute('INSERT INTO meteorological_station VALUES (?,?)',('MAP-REF',point.ExportToJson()))
for u in range(1,5):db.execute('INSERT INTO water_management_unit VALUES (?,?)',(u,f'MAP-U{u}'))
dates=[(datetime.date(2025,7,15)+datetime.timedelta(days=8*i)).isoformat() for i in range(3)]
for j,d in enumerate(dates,1):db.execute('INSERT INTO satellite_acquisition VALUES (?,?,?)',(j,f'SYN-MAP-{j}',d))
parcels=[]
for r in csv.DictReader(open(root/'data/portal_components.csv')):
    n=int(r['n']);u=int(r['unit_no']);code=f'MAP-{n:03d}'
    obj=json.loads(r['geometry_json']);g=ogr.CreateGeometryFromJson(json.dumps(obj));assert g.IsValid()
    area=g.GetArea();assert area>0
    db.execute('INSERT INTO agricultural_parcel VALUES (?,?,?,?,?)',(n,u,code,area,r['geometry_json']))
    parcels.append(dict(code=code,unit=f'MAP-U{u}',area_m2=area,crop=['Cotton','Maize','Wheat'][n%3],geometry=obj))
    for j,d in enumerate(dates,1):
        bad=(n+j)%19==0
        db.execute('INSERT INTO environmental_observation VALUES (?,?,?,?,?,?,?)',(n,j,None if bad else (28+(n*7+j*9)%42)/10,None if bad else (28+(n*3+j*7)%53)/100,None if bad else 26+(n*3+j*2)%15,'cloud_affected' if bad else 'valid','synthetic'))
        day=(datetime.date(2025,7,12)+datetime.timedelta(days=8*(j-1))).isoformat()
        db.execute('INSERT INTO irrigation_event VALUES (?,?,?,?)',(n,day,round(area*(8+(n+j)%9)/1000,2),'synthetic'))
data=dict(srs='EPSG:32637',center=center,parcels=parcels)
sql=(root/'sql/09_portal_queries.sql').read_text()
for name,body in re.findall(r'CREATE OR REPLACE VIEW (portal_q\d) AS\s*(.*?);',sql,re.S):
    db.execute('CREATE VIEW '+name+' AS '+body)
    data[name[-2:]]=[dict(row) for row in db.execute('SELECT * FROM '+name)]
assert len(parcels)==200 and len(data['q1'])==600 and len(data['q2'])==12 and len(data['q4'])==200 and len(data['q5'])==200
assert len(data['q3'])==sum(x['quality']=='valid' and x['eta']>5.5 for x in data['q1'])
(root/'portal/data.js').write_text('window.PORTAL_DATA = '+json.dumps(data,separators=(',',':'),ensure_ascii=False)+';\n')
summary=[]
for d in dates:
    valid=[x for x in data['q1'] if x['date']==d and x['quality']=='valid']
    high=[x for x in data['q3'] if x['date']==d]
    area=sum(p['area_m2'] for p in parcels if any(x['code']==p['code'] for x in valid))
    weighted=sum(p['area_m2']*x['eta'] for p in parcels for x in valid if p['code']==x['code'])/area
    summary.append(dict(date=d,valid=len(valid),above=len(high),weighted_eta=round(weighted,3)))
stats=dict(count=len(parcels),area_ha=round(sum(p['area_m2'] for p in parcels)/10000,2),daily=summary,nearby=sum(x['within_750'] for x in data['q4']),nearest_m=round(min(x['distance_m'] for x in data['q4']),2),irrigation_m3=round(sum(x['volume_m3'] for x in data['q5']),2),first_history=[x for x in data['q1'] if x['code']=='MAP-001'],first_units=[x for x in data['q2'] if x['date']==dates[0]])
(root/'tests/portal_summary.json').write_text(json.dumps(stats,indent=2)+'\n')
print(json.dumps(stats,indent=2))
