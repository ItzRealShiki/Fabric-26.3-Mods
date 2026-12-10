from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
import requests, os

OUT = "Marsch_und_Geest_Leon_Tayler_Rossberg.pptx"
IMG = "/tmp/praesi_imgs"
os.makedirs(IMG, exist_ok=True)
sources = {
 "deich": ("https://thumb.wikimedia.org/wikipedia/commons/thumb/5/51/Deich-nordstrand.jpg/1280px-Deich-nordstrand.jpg", "Deich-Nordstrand – Dirk Ingo Franke, CC BY-SA 2.0 DE, Wikimedia Commons, https://commons.wikimedia.org/wiki/File:Deich-nordstrand.jpg"),
 "heide": ("https://thumb.wikimedia.org/wikipedia/commons/thumb/7/73/Heide_bei_Wesel%2C_L%C3%BCneburg_Heath_Nature_Park.jpg/1280px-Heide_bei_Wesel%2C_L%C3%BCneburg_Heath_Nature_Park.jpg", "Heide bei Wesel – Christiane W.E.G., CC BY-SA 4.0, Wikimedia Commons, https://commons.wikimedia.org/wiki/File:Heide_bei_Wesel,_L%C3%BCneburg_Heath_Nature_Park.jpg"),
 "queller": ("https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/Queller.jpg/1280px-Queller.jpg", "Queller – Rhetos, CC0 1.0, Wikimedia Commons, https://commons.wikimedia.org/wiki/File:Queller.jpg")
}
for key,(url,_) in sources.items():
    try:
        r=requests.get(url,timeout=25,headers={"User-Agent":"Mozilla/5.0"})
        r.raise_for_status()
        path=os.path.join(IMG,key+".jpg")
        open(path,"wb").write(r.content)
        if len(r.content)>5000: sources[key]=(path,sources[key][1])
    except Exception as e:
        print("Image download failed",key,e)

prs=Presentation()
prs.slide_width=Inches(13.333); prs.slide_height=Inches(7.5)
NAVY=RGBColor(20,42,58); TEAL=RGBColor(32,126,128); GREEN=RGBColor(91,128,88)
SAND=RGBColor(232,216,184); CREAM=RGBColor(248,247,241); INK=RGBColor(39,54,60)
WHITE=RGBColor(255,255,255); PALE=RGBColor(226,238,232); BLUE=RGBColor(224,237,239)
MUTED=RGBColor(103,119,120)

def bg(slide,c=CREAM):
    sh=slide.shapes.add_shape(MSO_SHAPE.RECTANGLE,0,0,prs.slide_width,prs.slide_height)
    sh.fill.solid(); sh.fill.fore_color.rgb=c; sh.line.fill.background()
    slide.shapes._spTree.remove(sh._element); slide.shapes._spTree.insert(2,sh._element)

def txt(slide,x,y,w,h,text,size=18,color=INK,bold=False,align=None):
    box=slide.shapes.add_textbox(Inches(x),Inches(y),Inches(w),Inches(h))
    tf=box.text_frame; tf.clear(); tf.word_wrap=True
    tf.margin_left=Inches(.06); tf.margin_right=Inches(.06); tf.margin_top=Inches(.04); tf.margin_bottom=Inches(.02)
    for i,line in enumerate(text.split("\n")):
        p=tf.paragraphs[0] if i==0 else tf.add_paragraph()
        p.text=line; p.font.name="Aptos"; p.font.size=Pt(size); p.font.bold=bold; p.font.color.rgb=color
        p.space_after=Pt(7)
        if align is not None: p.alignment=align
    return box

def pill(slide,x,y,w,h,label,fill=PALE,fg=TEAL,size=13):
    sh=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(h))
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.fill.background()
    tf=sh.text_frame; tf.clear(); tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.text=label; p.alignment=PP_ALIGN.CENTER
    p.font.name="Aptos"; p.font.size=Pt(size); p.font.bold=True; p.font.color.rgb=fg
    return sh

def card(slide,x,y,w,h,heading,body,fill=WHITE,accent=TEAL):
    sh=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(x),Inches(y),Inches(w),Inches(h))
    sh.fill.solid(); sh.fill.fore_color.rgb=fill; sh.line.color.rgb=RGBColor(225,229,222)
    bar=slide.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(x),Inches(y+.12),Inches(.08),Inches(h-.24))
    bar.fill.solid(); bar.fill.fore_color.rgb=accent; bar.line.fill.background()
    txt(slide,x+.22,y+.18,w-.4,.42,heading,18,NAVY,True)
    if body: txt(slide,x+.22,y+.72,w-.42,h-.82,body,15,INK)
    return sh

def footer(slide,sentence,n):
    sh=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE,Inches(.45),Inches(6.76),Inches(12.42),Inches(.48))
    sh.fill.solid(); sh.fill.fore_color.rgb=NAVY; sh.line.fill.background()
    tf=sh.text_frame; tf.clear(); tf.vertical_anchor=MSO_ANCHOR.MIDDLE
    p=tf.paragraphs[0]; p.text="MERKSATZ: "+sentence
    p.font.name="Aptos"; p.font.size=Pt(13); p.font.bold=True; p.font.color.rgb=WHITE; p.margin_left=Inches(.18)
    txt(slide,12.35,6.32,.45,.25,str(n),10,MUTED,False,PP_ALIGN.RIGHT)

def heading(slide,tag,name):
    pill(slide,.55,.42,2.2,.35,tag.upper())
    txt(slide,.55,.9,12,.62,name,29,NAVY,True)
    r=slide.shapes.add_shape(MSO_SHAPE.RECTANGLE,Inches(.55),Inches(1.62),Inches(.75),Inches(.06))
    r.fill.solid(); r.fill.fore_color.rgb=TEAL; r.line.fill.background()

def photo(slide,key,x,y,w,h):
    item=sources.get(key)
    if item and os.path.exists(item[0]):
        slide.shapes.add_picture(item[0],Inches(x),Inches(y),width=Inches(w),height=Inches(h))
    else:
        card(slide,x,y,w,h,"Bild", "Das Foto konnte beim Erstellen nicht geladen werden.",BLUE,TEAL)

# 1 cover
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s,NAVY)
for y,h,c in [(5.15,2.35,TEAL),(5.8,1.7,GREEN),(6.35,1.15,SAND)]:
    z=s.shapes.add_shape(MSO_SHAPE.RECTANGLE,0,Inches(y),prs.slide_width,Inches(h)); z.fill.solid(); z.fill.fore_color.rgb=c; z.line.fill.background()
pill(s,.8,.78,2.4,.42,"GEOGRAPHIE · PROJEKT",RGBColor(42,72,83),WHITE,14)
txt(s,.8,1.55,11.8,1.35,"Marsch und Geest",42,WHITE,True)
txt(s,.85,3.0,10.8,.85,"Zwei Landschaften – zwei unterschiedliche Entstehungswege",22,RGBColor(220,232,229))
txt(s,.85,4.35,6.5,.55,"Leon Tayler Roßberg",18,WHITE,True)
footer(s,"Die Marsch wurde vom Wasser geprägt, die Geest vom Eis.",1)

# 2 overview
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Überblick","Zwei Landschaften in Norddeutschland")
card(s,.7,2.05,5.8,3.85,"Marsch","• Flach und tief gelegen\n• Häufig an der Nordseeküste und an Flüssen\n• Durch Ablagerungen von Meer und Flüssen entstanden\n• Meist schwerer, nährstoffreicher Boden",BLUE,TEAL)
card(s,6.85,2.05,5.8,3.85,"Geest","• Höher gelegen und eher trocken\n• Durch Eiszeiten, Gletscher und Schmelzwasser geformt\n• Meist sandiger und nährstoffärmerer Boden\n• Oft mit Wäldern und Heideflächen",PALE,GREEN)
footer(s,"Marsch und Geest liegen teilweise nebeneinander, sind aber ganz unterschiedlich.",2)

# 3 definition
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Grundlagen","Was sind Marsch und Geest?")
txt(s,.8,2.0,5.6,.6,"Marsch",24,TEAL,True)
txt(s,.8,2.65,5.6,2.5,"Die Marsch ist eine flache Landschaft. Sie liegt häufig an der Küste oder an großen Flüssen. Meer und Flüsse haben dort über lange Zeit feines Material abgelagert.",18)
txt(s,6.9,2.0,5.6,.6,"Geest",24,GREEN,True)
txt(s,6.9,2.65,5.6,2.5,"Die Geest liegt höher und ist meist trockener. Sie entstand vor allem während der Eiszeiten, als Gletscher Gestein, Sand und Kies ablagerten.",18)
pill(s,1.0,5.55,4.9,.55,"WASSER → MARSCH",BLUE,TEAL,17); pill(s,7.1,5.55,4.9,.55,"EIS → GEEST",PALE,GREEN,17)
footer(s,"Die Entstehung erklärt, warum sich die Böden so stark unterscheiden.",3)

# 4 formation marsh
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Entstehung","Wie ist die Marsch entstanden?")
steps=[("1 · Gezeiten","Bei Ebbe und Flut wird Material bewegt."),("2 · Ablagerung","Sand, Schluff und Ton bleiben liegen."),("3 · Pflanzen","Queller bremst das Wasser und hält Schlick fest."),("4 · Landgewinn","Aus Watt wird Salzwiese und mit der Zeit Land.")]
for i,(a,b) in enumerate(steps):
    x=.55+i*3.18; card(s,x,2.15,2.8,2.55,a,b,WHITE,TEAL)
    if i<3: txt(s,x+2.83,3.1,.28,.45,"›",25,TEAL,True,PP_ALIGN.CENTER)
photo(s,"queller",.85,4.95,2.15,1.25)
txt(s,3.25,5.05,8.9,.9,"Menschen bauten später Deiche und legten Gräben zur Entwässerung an.",17,NAVY,True)
footer(s,"Wasser lagert Material ab, Pflanzen halten es fest und so wächst neues Land.",4)

# 5 marsh soil
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Marschboden","Böden und Nutzung der Marsch")
card(s,.7,2.0,5.55,3.8,"Eigenschaften","• Viel Ton und Schluff\n• Hält Wasser und Nährstoffe gut fest\n• Sehr fruchtbar, aber bei Nässe schwer und klebrig",BLUE,TEAL)
card(s,6.55,2.0,5.95,3.8,"Nutzung","• Ackerbau: Getreide, Raps und Gemüse\n• Wiesen und Weiden mit Kühen und Schafen\n• Entwässerungsgräben leiten überschüssiges Wasser ab",WHITE,GREEN)
photo(s,"deich",9.15,4.75,2.65,1.15)
footer(s,"Der nährstoffreiche Marschboden ist wertvoll für die Landwirtschaft.",5)

# 6 formation geest
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Entstehung","Wie ist die Geest entstanden?")
card(s,.65,2.05,3.85,3.55,"Gletscher","Während der Eiszeiten schoben sich Gletscher aus Skandinavien nach Norddeutschland. Sie transportierten Gestein, Sand und Kies.",WHITE,GREEN)
card(s,4.75,2.05,3.85,3.55,"Schmelzwasser","Als das Eis schmolz, verteilte das Wasser Sand, Kies und kleinere Steine über das Land.",BLUE,TEAL)
card(s,8.85,2.05,3.85,3.55,"Wind","Später bewegte der Wind den Sand weiter und veränderte die Landschaft zusätzlich.",WHITE,SAND)
footer(s,"Gletscher, Schmelzwasser und Wind formten die Geest.",6)

# 7 geest soil
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Geestboden","Böden und Nutzung der Geest")
card(s,.65,2.0,5.7,3.85,"Eigenschaften","• Meist sandig und trocken\n• Weniger Nährstoffe\n• Wasser wird nicht lange gespeichert\n• Leichter zu bearbeiten als schwerer Marschboden",PALE,GREEN)
card(s,6.65,2.0,5.95,3.85,"Nutzung","• Landwirtschaft: Getreide und Mais, wenn der Boden geeignet ist\n• Wiesen und Weiden mit Rindern\n• Wälder und Heideflächen\n• Heidekraut und Wacholder sind typisch",WHITE,TEAL)
photo(s,"heide",9.25,4.8,2.6,1.0)
footer(s,"Auf der Geest wachsen auch Pflanzen, die mit trockenem, nährstoffarmem Boden klarkommen.",7)

# 8 comparison
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Vergleich","Marsch und Geest im direkten Vergleich")
pill(s,.85,2.0,3.3,.52,"MERKMAL",NAVY,WHITE,15); pill(s,4.45,2.0,3.6,.52,"MARSCH",BLUE,TEAL,15); pill(s,8.35,2.0,4.0,.52,"GEEST",PALE,GREEN,15)
for i,(a,b,c) in enumerate([("Lage","Flach und tief","Höher gelegen"),("Entstehung","Meer und Flüsse","Gletscher und Schmelzwasser"),("Boden","Schwer, tonig, nährstoffreich","Sandig, trocken, nährstoffärmer"),("Nutzung","Ackerbau und Tierhaltung","Landwirtschaft, Wälder und Heide")]):
    y=2.72+i*.78
    card(s,.85,y,3.3,.62,a,"",WHITE,NAVY); card(s,4.45,y,3.6,.62,b,"",BLUE,TEAL); card(s,8.35,y,4.0,.62,c,"",PALE,GREEN)
footer(s,"Die Marsch ist vom Wasser geprägt, die Geest von den Eiszeiten.",8)

# 9 conclusion
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Fazit","Was bleibt wichtig?")
txt(s,.85,2.05,11.6,.65,"Beide Landschaften sind über sehr lange Zeit entstanden.",24,NAVY,True)
card(s,.85,3.0,5.5,2.35,"Marsch","Meer und Flüsse lagerten Material ab. Dadurch entstand fruchtbarer, schwerer Boden.",BLUE,TEAL)
card(s,6.7,3.0,5.5,2.35,"Geest","Gletscher und Schmelzwasser formten eine höher gelegene Landschaft mit meist sandigem Boden.",PALE,GREEN)
txt(s,1.0,5.75,11.3,.45,"Die Unterschiede erkennt man bis heute an Boden, Landschaft und Nutzung.",17,MUTED,False,PP_ALIGN.CENTER)
footer(s,"Wasser und Eis haben Norddeutschlands Landschaften unterschiedlich geformt.",9)

# 10 sources and photo credits
s=prs.slides.add_slide(prs.slide_layouts[6]); bg(s); heading(s,"Quellen","Quellen und Bildnachweise")
txt(s,.8,2.0,5.7,.45,"Inhaltliche Grundlage",19,NAVY,True)
txt(s,.85,2.55,5.65,3.65,"• Projektmappe „Marsch und Geest“ (eigene Ausarbeitung).\n• Geologische Kartieranleitung – Entstehung und Zusammensetzung der Marsch.\n• Bundesinformationszentrum Landwirtschaft (BZL) – Boden und landwirtschaftliche Nutzung.\n• Naturpark Wildeshauser Geest – Entstehung der Geest.",14)
txt(s,6.8,2.0,5.7,.45,"Bildnachweise",19,NAVY,True)
credits="\n".join("• "+sources[k][1] for k in ("deich","heide","queller"))
txt(s,6.85,2.5,5.7,3.8,credits,11)
footer(s,"Gute Quellen machen die Inhalte nachvollziehbar.",10)

prs.save(OUT)
print("Created",OUT,os.path.getsize(OUT))
