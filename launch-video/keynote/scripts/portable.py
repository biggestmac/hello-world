from pathlib import Path
import base64
root=Path(__file__).resolve().parents[1]
def uri(p,t):
 return 'data:'+t+';base64,'+base64.b64encode((root/p).read_bytes()).decode()
s=(root/'index.html').read_text()
for f,mime in [('assets/art/mark.png','image/png'),('poster.jpg','image/jpeg'),('captions/keynote.vtt','text/vtt'),('captions/keynote.srt','application/x-subrip'),('renders/watch.mp4','video/mp4')]:
 s=s.replace(f,uri(f,mime))
s=s.replace('renders/SideQuest-IRL.mp4','#save').replace('</body>',"""<script>
const v=document.querySelector('video');document.querySelector('nav a').href=v.src;
</script></body>""")
(root/'renders/SideQuest-offline.html').write_text(s)
