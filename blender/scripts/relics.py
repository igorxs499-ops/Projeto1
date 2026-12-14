"""Conjuntos para as arenas, mercado, cripta e acampamentos."""
from forge import *
def details(post,spire,lancet):
    o=Form("Keg",1.24)
    o.profile('wood',(0,0,0),[(0,.32,.32),(.09,.35,.35),(.52,.39,.39),(.91,.34,.34),(.98,.33,.33)],14,0,False)
    for j in [.094,.34,.69,.926]:
        r=.36 if j in [.094,.926] else .397
        o.profile('iron',(0,0,j),[(-.036,r,r),(.036,r,r)],14,0,False)
    for j in range(14):
        a=j*tau/14
        o.tube('branch',[(r*cos(a),r*sin(a),z) for r,z in [(.33,0),(.389,.52),(.33,.98)]],.008,4)
    o.finish()
    o=Form('Crate',1.25)
    for j in range(5):o.block('wood',(0,0,.102+j*.208),(1.08,1,.203),.02)
    for i in [-1,1]:
        for j in [-1,1]:
            o.block('branch',(i*.491,j*.45,.516),(.156,.155,1.08))
            o.tube('wood',[(i*.43,j*.54,.086),(-i*.43,j*.54,.97)],.062,5)
    for k in [.064,.98]:o.block('iron',(0,0,k),(1.11,1.08,.083))
    o.finish()
    o=Form('Market',1.91)
    for x in [-1.78,1.78]:
        for y in [-.88,.88]:o.tube('wood',[(x,y,0),(x,y,3.28-y*.34)],.094)
    for j in range(11):
        x=-1.945+j*.353
        m='velvet' if j%2 else 'linen'
        o.prism(m,[(x,2.922),(x+.36,2.922),(x+.179,2.35+R(-.1,.1))],-1.13,.041)
        o.pivot((x+.18,0,3.2),(.32,0,0))
        o.block(m,(0,0,0),(.36,2.42,.076))
        o.pivot()
    for h in [.17,1.05]:o.block('wood',(0,0,h),(3.6,2,.134))
    for j in range(7):
        x=-1.45+j*.47
        o.profile('carving' if j%2 else 'azure',(x,.3,1.12),[(0,.108,.108),(.12,.179,.179),(.25,.166,.166),(.389,.086,.086),(.438,.105,.105)],9)
    o.finish()
    o=Form("Belfry",2.7)
    for i in [-1,1]:
        post(o,i*2,0,0,7,.48)
        spire(o,i*2,0,7,.56,3.2)
    o.block('wood',(0,0,6.5),(5.6,.6,.62))
    for j in range(9):
        o.pivot((0,0,6.22-j*.258),(0,0,pi*.5*(j%2)))
        o.ring("iron",(0,0,0),.163,.046,8)
    o.pivot()
    o.profile('brass',(0,0,1.78),[(0,1.38,1.38),(.156,1.42,1.42),(.48,1.07,1.07),(1.81,.84,.84),(2,.55,.55),(2.12,.205,.205)],20)
    for z,r in [(2.06,1.34),(3.17,.938),(3.5,.91)]:o.profile('iron',(0,0,z),[(0,r,r),(.082,r,r)],20)
    o.orb('iron',(0,0,1.59),(.33,.33,.55))
    o.finish()
    o=Form('Effigy',1.72)
    for j in range(3):o.block('carving',(0,0,j*.21+.11),(1.59-.21*j,1.42-.19*j,.223))
    o.profile('limestone',(0,0,.57),[(0,.57,.49),(.23,.48,.42),(1.51,.33,.32),(2.31,.44,.34),(2.46,.29,.31)],22,.101)
    o.orb('carving',(0,-.106,3.136),(.239,.25,.345))
    o.profile('limestone',(0,.07,2.83),[(0,.35,.226),(.359,.323,.236),(.667,.245,.221),(.762,.027,.029)],15,.04)
    for i in [-1,1]:
        o.tube('limestone',[(i*.39,0,2.746),(i*.563,-.12,2.204),(i*.22,-.516,2.45)],[.221,.184,.124],10)
        o.orb("carving",(i*.19,-.54,2.506),(.125,.111,.145))
        for j in range(6):o.tube('carving',[(i*.21,.169,2.126),(i*.68,.36,2.41+.058*j),(i*(1.28-.084*j),.54,3.63+.172*j)],[.094,.119,.003],6)
    o.ring('brass',(0,.193,3.27),.612,.051)
    o.orb('soul',(0,-.603,2.615),(.165,.165,.165))
    o.finish()
    o=Form("Mother",2.62)
    for j in range(15):
        a=j*tau/15
        p=V((cos(a),sin(a),0))
        o.tube('branch',[p*6.2,p*3.57+V((0,0,.49)),p*1.88+V((0,0,2)),p+V((0,0,6.7))],[.1,.51,.78,.43],8)
        o.tube('wood',[p*1.8,p*1.33+V((0,0,4)),p*1.36+V((0,0,9.17)),p*R(2,4)+V((0,0,13)),p*R(4,7)+V((0,0,17))],[.79,.85,.56,.324,.038],9)
        for k in range(3):
            v=V((cos(a+.72*k),sin(a+.72*k),0))
            o.tube('branch',[p*1.33+V((0,0,6.33+k)),p*3.75+V((0,0,8.26+k)),v*3+p*6+V((0,0,8.87+k*1.88)),v*R(1,4)+p*R(7,11)+V((0,0,11+k*2.39))],[.48,.379,.167,.027],7)
            if k==1:
                end=v*3+p*6+V((0,0,10.75))
                o.tube('wood',[end,end-V((0,0,2.94))],.045,5)
                o.orb('ember',end-V((0,0,2.94)),(.14,.14,.28),7,4)
    for j in [2.25,2.46]:o.ring('brass',(0,-2.18,5.37),j,.064)
    o.finish()
    o=Form("Vault",2.5)
    for i in [-1,1]:
        post(o,i*5,0,0,8,.86)
        for j in range(3):
            o.tube('carving',[(i*(5-j*.24)*(1-u*u),j*.29,7+u*(4-j*.32)) for u in [q*.1 for q in range(11)]],.398,8,False)
            o.tube('iron',[(i*4.3,0,9),(i*3.9,0,1.54+j*.64)],.042,6)
        lancet(o,i*5,-.84,1,.41,5.7,True)
    o.ring('brass',(0,0,9.51),1.6,.121)
    o.ring('soul',(0,0,9.51),1.26,.069)
    o.finish()
    o=Form("Rest",1.47)
    for j in range(5):o.block('wood',(0,-.55+j*.27,1.04),(2.66,.262,.132))
    for i in [-1,1]:
        for j in [-1,1]:o.tube('wood',[(i*1.12,j*.51,0),(i*1.01,j*.46,.992)],[.075,.11],6)
    for j in range(4):
        o.pivot((-.45,.11,1.14+j*.123),(0,0,R(-.5,.5)))
        o.block('leather',(0,0,0),(.588,.41,.111))
        o.block('linen',(0,-.021,0),(.54,.409,.078))
    o.pivot()
    for j in range(3):
        x=.46+j*.21
        o.profile('linen',(x,0,1.1),[(0,.068,.068),(.24+j*.1,.066,.066)],8)
        o.orb('ember',(x,0,1.414+j*.1),(.04,.046,.093),7,4)
    o.finish()
    o=Form("Stair",2.9)
    for j in range(6):o.block('carving',(0,.27*j,.061*(6-j)),(4.25,.296,.122*(6-j)),.024)
    o.finish()
