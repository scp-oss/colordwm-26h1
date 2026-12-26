import sys
# name sdr_nits rW gW bW rD gD bD : gamma2.2 fix + per-level gains (W at SDR white, D at 10-25% gray, interpolated by signal level)
m1,m2,c1,c2,c3=0.1593017578125,78.84375,0.8359375,18.8515625,18.6875
def eotf(e):
    p=e**(1/m2); return (max(p-c1,0)/(c2-c3*p))**(1/m1)
def oetf(y):
    y=min(max(y,0),1); p=y**m1; return ((c1+c2*p)/(1+c3*p))**m2
def srgb_oetf(v): return 12.92*v if v<=0.0031308 else 1.055*v**(1/2.4)-0.055
name=sys.argv[1]; sdr=float(sys.argv[2])/10000; W=list(map(float,sys.argv[3:6])); D=list(map(float,sys.argv[6:9]))
def chan(e,ci):
    y=eotf(e)
    if y<sdr:
        s=srgb_oetf(y/sdr)                  # signal level 0..1
        t=min(max((s-0.2)/0.8,0),1)         # 0 at <=20%, 1 at 100%
        g=D[ci]+(W[ci]-D[ci])*t
        y=(s**2.2)*sdr*g
    else:
        y=y*W[ci]
    return oetf(y)
N=33; t=[[chan(i/(N-1),c) for i in range(N)] for c in range(3)]
L=['TITLE "%s"'%name,'LUT_3D_SIZE %d'%N]
for b in range(N):
    for g in range(N):
        for r in range(N): L.append('%.6f %.6f %.6f'%(t[0][r],t[1][g],t[2][b]))
open(name+'.cube','w').write('\n'.join(L)+'\n')
