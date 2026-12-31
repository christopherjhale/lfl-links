#!/bin/bash
export PATH=/opt/homebrew/bin:/usr/local/bin:$PATH
M="$HOME/Desktop/Claude Workspace/Media"
W="$M/_work_2026-12-30_tt3"
cd "$W"
FONT=/System/Library/Fonts/Supplemental/Georgia.ttf
echo start > enc.txt
cp ../_work_2026-12-30_tt2/wmv.png wmv.png
rm -f gaza_src.mp4 gaza.srt
ffmpeg -nostdin -y -v error -t 35.6 -i fran_src.mp4 -c:v libx264 -preset veryfast -crf 16 -c:a aac -b:a 160k fran_t.mp4 2>>enc.txt
ffmpeg -nostdin -y -v error -t 70.0 -i hicks_src.mp4 -c:v libx264 -preset veryfast -crf 16 -c:a aac -b:a 160k hicks_t.mp4 2>>enc.txt
/usr/bin/python3 - <<'EOF'
hdr=open('../_work_2026-12-30_tt2/stl.ass').read().split('[Events]')[0]
cues={'fran':[('0:00:00.00','0:00:04.20','“Good evening, Holy Father.” “Good evening, how are you?”'),
       ('0:00:04.20','0:00:09.90','“I am well, thank God. Forgive me, I was at Holy Mass.”'),
       ('0:00:10.20','0:00:14.30','“Ah, at Mass. So tell me, what did you eat today?”'),
       ('0:00:15.60','0:00:21.20','“The rest of the chicken, the wings.”'),
       ('0:00:30.30','0:00:35.40','“Even the doctor had chicken.”')],
'hicks':[('0:00:00.00','0:00:08.20','At the same time, this feast invites us to look at the present.'),
       ('0:00:09.08','0:00:13.60','Just as Irish immigrants once came to this country seeking hope and opportunity,'),
       ('0:00:14.76','0:00:19.62','today many immigrants come to our nation leaving everything behind,'),
       ('0:00:20.64','0:00:24.52','seeking a better life for themselves and their families.'),
       ('0:00:25.30','0:00:31.56','As followers of Jesus Christ, we are called not to see them as strangers,'),
       ('0:00:31.56','0:00:40.48','but as brothers and sisters, welcoming them with respect and walking together in faith.'),
       ('0:00:42.30','0:00:51.38','On this St. Patrick’s Day, the question is both simple and important.'),
       ('0:00:52.82','0:00:56.26','Will we remember our own story?'),
       ('0:00:57.14','0:01:00.86','Will we welcome others as brothers and sisters?'),
       ('0:01:01.68','0:01:09.74','Will we cast our nets wider just as Christ asked us to do?')]}
for n,cs in cues.items():
    out=hdr+'[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n'
    for a,b,txt in cs:
        out+='Dialogue: 0,%s,%s,LFL,,0,0,0,,%s\n'%(a,b,txt)
    open(n+'.ass','w').write(out)
EOF
mk () { # name crop date credit bitrate final
  n=$1
  ffmpeg -nostdin -y -v error -i ${n}_t.mp4 -i wmv.png -filter_complex "[0:v]$2,scale=1080:1920:flags=lanczos,setsar=1,fps=30,subtitles=$n.ass[v];[1:v]scale=440:-1[w];[v][w]overlay=60:150[b];[b]drawtext=fontfile=$FONT:text='$3':fontcolor=0xFCFBF7:fontsize=40:x=w-tw-60:y=165:box=1:boxcolor=0x1B3A5C@0.85:boxborderw=18,drawtext=fontfile=$FONT:text='$4':fontcolor=0xFCFBF7:fontsize=32:x=60:y=h-420:box=1:boxcolor=0x1B3A5C@0.8:boxborderw=14[o]" -map "[o]" -map 0:a -c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart ${n}_base.mp4 2>> enc.txt
  CRF=20 bash "$HOME/.claude/projects/-Users-christopherhale/memory/lfl_dissolve_outro.sh" ${n}_base.mp4 ${n}_v.mp4 >> enc.txt 2>&1
  ffmpeg -nostdin -y -v error -i ${n}_v.mp4 -c:v libx264 -preset veryfast -b:v $5 -maxrate $5 -bufsize 2400k -c:a aac -b:a 96k -movflags +faststart ${n}_vweb.mp4 2>> enc.txt
  ffmpeg -nostdin -y -v error -i ${n}_vweb.mp4 -vf "fps=1/4,scale=216:-1,tile=8x2" -frames:v 1 ${n}_vsheet.jpg 2>> enc.txt
  ffmpeg -nostdin -y -v error -ss 6 -i ${n}_vweb.mp4 -frames:v 1 -vf scale=540:-1 ${n}_thumb.jpg 2>> enc.txt
  cp ${n}_v.mp4 "$6"
  rm -f ${n}_base.mp4 ${n}_v.mp4
  echo "$n $(stat -f%z ${n}_vweb.mp4)" >> enc.txt
}
mk fran "crop=523:930:850:0" "January 2025" "Video\: Vatican News" 1500k "$M/2025-01-22 — Vatican News — Pope Francis Video Call with Holy Family Parish in Gaza vertical full-frame (LFL subtitles, LFL watermark, LFL outro, 0.7 dissolve).mp4"
mk hicks "crop=607:1080:570:0" "March 17, 2026" "Video\: St. Patrick’s Cathedral" 1300k "$M/2026-03-17 — St. Patrick’s Cathedral — Archbishop Hicks Immigrants Past and Present vertical full-frame (LFL subtitles, LFL watermark, LFL outro, 0.7 dissolve).mp4"
rm -f fran_t.mp4 hicks_t.mp4
/usr/bin/python3 - <<'EOF'
import base64, json
for n in ["fran_vweb.mp4","fran_vsheet.jpg","fran_thumb.jpg","hicks_vweb.mp4","hicks_vsheet.jpg","hicks_thumb.jpg"]:
    b=base64.b64encode(open(n,'rb').read()).decode()
    json.dump({"message":"temp media","committer":{"name":"Christopher Hale","email":"chris@thelettersfromleo.com"},"content":b},open(n+'.json','w'))
EOF
for n in fran_vweb.mp4 fran_vsheet.jpg fran_thumb.jpg hicks_vweb.mp4 hicks_vsheet.jpg hicks_thumb.jpg; do gh api -X PUT repos/christopherjhale/lfl-links/contents/tmp/f30_$n --input $n.json > /dev/null 2>>enc.txt; echo "push $n:$?" >> enc.txt; sleep 1; done
rm -f *.json
echo ALLDONE >> enc.txt
