#!/usr/bin/env python3
"""Select 200 valid polygon components from the supplied dissolved GPKG.
Run with system Python + GDAL: /usr/bin/python3 scripts/select_parcels.py /path/source.gpkg
No ownership attributes retained. Source CRS must be EPSG:32637.
"""
import csv, json, sys, statistics
from pathlib import Path
from osgeo import ogr, osr
ogr.UseExceptions()
root=Path(__file__).resolve().parents[1]
ds=ogr.Open(sys.argv[1]); layer=ds.GetLayer(0)
assert layer.GetSpatialRef().GetAuthorityCode(None)=='32637'
src=layer.GetNextFeature(); geom=src.GetGeometryRef()
wgs=osr.SpatialReference(); wgs.ImportFromEPSG(4326); wgs.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
utm=osr.SpatialReference(); utm.ImportFromEPSG(32637); utm.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
x0,y0,_=osr.CoordinateTransformation(wgs,utm).TransformPoint(38.99,36.82)
c=[]
for i in range(geom.GetGeometryCount()):
    g=geom.GetGeometryRef(i)
    if not g.IsValid() or not 20000<=g.GetArea()<=300000: continue
    p=g.Centroid(); x,y=p.GetX(),p.GetY()
    c.append(((x-x0)**2+(y-y0)**2,i+1,g.Clone(),x,y))
selected=sorted(c,key=lambda x:(x[0],x[1]))[:200]
assert len(selected)==200
mx=statistics.median(p[3] for p in selected); my=statistics.median(p[4] for p in selected)
rows=[]
for n,(_,i,g,x,y) in enumerate(selected,1):
    # Round to centimetres for a compact transport representation; validate after rounding.
    obj=json.loads(g.ExportToJson())
    obj['coordinates']=[[[round(p[0],2),round(p[1],2)] for p in ring] for ring in obj['coordinates']]
    g=ogr.CreateGeometryFromJson(json.dumps(obj)); assert g.IsValid() and g.GetArea()>0
    unit=1+(x>=mx)+2*(y>=my)
    rows.append([n,i,unit,json.dumps(obj,separators=(',',':'))])
with open(root/'data/portal_components.csv','w',newline='') as f:
    wr=csv.writer(f);wr.writerow(['n','component_id','unit_no','geometry_json']);wr.writerows(rows)
print('Selected',len(rows),'of',geom.GetGeometryCount(),'components; UTM centre',round(x0,2),round(y0,2))
