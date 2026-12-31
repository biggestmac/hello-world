"""Text and sound captions timed to the picture. No dialogue is implied."""
from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
def stamp(seconds):
 ms=round(seconds*1000);m,ss=divmod(ms,60000);s,f=divmod(ss,1000)
 return f'00:{m:02}:{s:02}.{f:03}'
main=[
 (0,1.45,'[Clocklike plucks]'),
 (1.5,4.06,'How do you turn\nTuesday'),
 (4.38,6.4,'into a Sunday…'),
 (6.6,8.93,'Sundae?'),
 (9.33,12.93,'IRL Sidequest'),
 (13.1,14.32,'[Strings enter]'),
 (14.44,16.46,'Pick a quest.\nSix ideas for today.'),
 (17,19.23,'Sundae swap.\nOne dessert. Two decisions.'),
 (20.31,23.37,'Invite a friend.\nShare a link or a code.'),
 (24.12,25.47,'You pick the base.'),
 (25.77,27.45,'They pick the toppings.'),
 (27.56,30.55,'[Water laps. A spoon clinks.]'),
 (31.79,32.8,'[Camera shutter]'),
 (32.93,34.64,'Take a photo.'),
 (35.13,37.92,'Finish the quest.\nYour photo stays on this device.'),
 (38.07,39.32,'[Strings swell]'),
 (39.43,42.49,'Keep the memory.\nYour private photo journal.'),
 (42.65,44.43,'Sundae swap.\nTuesday, Dec 29.'),
 (45.13,47.9,'Day one.\n10 XP and a new streak.'),
 (49.11,52.51,'Remember that Tuesday?'),
 (53.33,56.74,'What will you do tomorrow?'),
 (57.42,58.67,'IRL Sidequest'),
 (58.85,61.41,'Life is the main quest.'),
 (61.59,63.97,'[Harbour sounds fade]')]
teaser=[(0,1.44,'How do you turn\nTuesday'),(1.51,2.92,'into a Sundae?'),(3.44,5.4,'Sundae swap.'),(5.65,7.4,'Invite a friend.'),(7.58,8.91,'[A spoon clinks]'),(9,11.39,'Keep the memory.'),(11.64,14.96,'IRL Sidequest\nLife is the main quest.')]
for name,entries in [('film',main),('teaser',teaser)]:
 for ext in ['srt','vtt']:
  body='WEBVTT\n\n' if ext=='vtt' else ''
  for i,(a,b,txt) in enumerate(entries,1):
   key=stamp(a)+' --> '+stamp(b)
   if ext=='srt':key=str(i)+'\n'+key.replace('.',',')
   body+=key+'\n'+txt+'\n\n'
  (root/'captions'/f'{name}.{ext}').write_text(body)
  if name=='film':(root/'audio/voiceover'/f'picture-captions.{ext}').write_text(body)
v=root/'audio/voiceover';cues=json.loads((v/'direction.json').read_text())['scenes']
(v/'NARRATION.md').write_text('# Optional read · unrecorded\n\nA friend is telling a story at the end of a summer day. Let the pause after Tuesday do the work. Smile on the double meaning of sundae.\n\n'+'\n\n'.join(f'**{a:.1f}–{b:.1f}s**  {txt}' for a,b,txt in cues)+'\n')

