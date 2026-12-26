"""Render a reproducible static overview from the published snapshot."""
from pathlib import Path
import json
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon,Patch
from matplotlib.collections import PatchCollection
root=Path(__file__).resolve().parents[1]
d=json.loads((root/'portal/data.js').read_text().split('=',1)[1].strip().rstrip(';'))
p=d['parcels'];day='2025-07-15';obs={r['code']:r for r in d['q1'] if r['date']==day}
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':11,'text.color':'#173d35','axes.labelcolor':'#38584f','xtick.color':'#527066','ytick.color':'#527066','axes.spines.top':False,'axes.spines.right':False})
fig=plt.figure(figsize=(13,8),facecolor='#eff4ec')
fig.text(.05,.94,'Harran Plain  |  Parcel decision support',fontsize=25,weight='bold')
fig.text(.05,.895,'200 source-derived polygons  •  15 July 2025  •  synthetic measurements',fontsize=12,color='#527066')
gs=fig.add_gridspec(2,3,left=.05,right=.96,bottom=.09,top=.84,wspace=.4,hspace=.65,width_ratios=[1.1,1.1,1])
ax=fig.add_subplot(gs[:,0:2]);ax.set_facecolor('#e6eddf')
colors=['#3c9a9b','#80bd8b','#e8ce62','#f5a34c','#d9684b'];labels=['≤3.5','3.5–4.5','4.5–5.5','5.5–6.5','>6.5']
for f in p:
 r=obs[f['code']];eta=r['eta'];col='#b7c3b3' if eta is None else colors[sum(eta>x for x in [3.5,4.5,5.5,6.5])]
 coords=f['geometry']['coordinates']
 ax.add_patch(Polygon(coords[0],closed=True,facecolor=col,edgecolor='white',lw=.25))
 for h in coords[1:]:ax.add_patch(Polygon(h,closed=True,facecolor='#e6eddf',edgecolor='none'))
ax.autoscale();ax.set_aspect('equal');ax.ticklabel_format(style='plain',useOffset=False);ax.set_xlabel('Easting (m)');ax.set_ylabel('Northing (m)')
ax.set_title('P-03  |  ETa thematic map',loc='left',weight='bold')
ax.legend(handles=[Patch(facecolor=c,label=l) for c,l in zip(colors+['#b7c3b3'],labels+['Missing'])],loc='upper center',bbox_to_anchor=(.5,-.13),ncol=3,frameon=False,fontsize=9)
ax.text(.95,.96,'↑ N',transform=ax.transAxes,ha='right',va='top',weight='bold')
a=fig.add_subplot(gs[0,2]);a.set_facecolor('#eff4ec');a.set_title('ETa threshold',loc='left',weight='bold')
a.pie([63,127,10],colors=['#d9684b','#80bd8b','#b7c3b3'],startangle=90,wedgeprops={'width':.32,'edgecolor':'#eff4ec'});a.text(0,0,'63\nabove 5.5',ha='center',va='center',weight='bold',fontsize=16)
a.legend(['Above','At or below','Missing'],loc='upper center',bbox_to_anchor=(.5,-.01),frameon=False,fontsize=9)
b=fig.add_subplot(gs[1,2]);b.set_facecolor('#eff4ec');b.set_title('P-01  |  MAP-001 history',loc='left',weight='bold');r=sorted([x for x in d['q1'] if x['code']=='MAP-001'],key=lambda x:x['date']);b.plot([x['date'][8:]+' Jul' for x in r],[x['eta'] for x in r],'-o',color='#258d76',lw=3);b.set_ylim(0,8);b.set_ylabel('ETa (mm/day)');b.grid(axis='y',alpha=.2)
for i,x in enumerate(r):b.annotate(str(x['eta']),(i,x['eta']),xytext=(0,8),textcoords='offset points',ha='center')
fig.text(.05,.025,'EPSG:32637  |  Source: supplied dissolved GPKG; not official parcel IDs. Values are illustrative, not SEBAL estimates.',fontsize=9,color='#527066')
fig.savefig(root/'outputs/Harran_Portal_Summary.jpg',dpi=130,bbox_inches='tight',pil_kwargs={'quality':87})
