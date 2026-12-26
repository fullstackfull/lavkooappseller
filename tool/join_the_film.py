"""Joins the frames kept by tool/film_the_platform_owner_test.dart into one film, at the pace they were drawn.

    python3 tool/join_the_film.py FOLDER_OF_THE_FRAMES FILM.mp4

A wait longer than 1.6 seconds is shortened, and more than that where the film would be longer than two minutes. What is there to be read stays longer. The time the tool waited for a new code of the authenticator is left out. Needs ffmpeg.
"""
import glob
import json
import os
import subprocess
import sys

LONGEST = 1.6
LONGEST_FILM = 118
TO_BE_READ = 2.4

folder, film = sys.argv[1], sys.argv[2]
moments = json.load(open(f'{folder}/moments.json'))
end = next(moment['at'] for moment in moments if moment['what'] == 'end')
opened = next(moment['at'] for moment in moments if moment['what'] == 'browser')
frames = [(int(os.path.basename(path)[:-4]), path) for path in sorted(glob.glob(f'{folder}/0*.png'))]

left_out, since = [], None
for moment in moments:
    if moment['what'] in ('cut', 'browser'):
        since = moment['at']
    if moment['what'] in ('go on', 'back in the app'):
        left_out.append((since, moment['at']))


def seconds_of(start, stop):
    gone = sum(max(0, min(stop, to) - max(start, frm)) for frm, to in left_out)
    return max(.04, (stop - start - gone) / 1000)


waits = [seconds_of(at, following) for (at, _), (following, _) in zip(frames, frames[1:] + [(end, '')])]
looks = [moment['at'] for moment in moments if moment['what'] == 'look']
read = [any(at <= look < following for look in looks) for (at, _), (following, _) in zip(frames, frames[1:] + [(end, '')])]
longest = LONGEST


def stays(index):
    return TO_BE_READ if read[index] else min(longest, waits[index])


while sum(stays(index) for index in range(len(frames))) + 8 > LONGEST_FILM:
    longest -= .02


def seen(number):
    """The browser keeps its picture without the fourth channel the app's have, and the joiner drops a picture that differs in that."""
    picture = f'{folder}/seen-{number}.png'
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f'{folder}/browser-{number}.png', '-pix_fmt', 'rgba', picture], check=True)
    return picture


shots = []
for index, (at, path) in enumerate(frames):
    following = frames[index + 1][0] if index + 1 < len(frames) else end
    if at <= opened < following:
        shots += [(path, 1.0), (seen(1), 3.0), (seen(2), 4.0)]
    else:
        shots.append((path, stays(index)))

with open(f'{folder}/shots.txt', 'w') as shot_list:
    for path, seconds in shots:
        shot_list.write(f"file '{os.path.abspath(path)}'\nduration {seconds:.3f}\n")
    shot_list.write(f"file '{os.path.abspath(shots[-1][0])}'\n")

subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{folder}/shots.txt',
                '-vf', 'scale=588:-2,fps=12,format=yuv420p', '-c:v', 'libx264', '-crf', '27', '-preset', 'veryslow',
                '-tune', 'animation', '-movflags', '+faststart', '-an', film], check=True)
print(f'{len(shots)} pictures, {sum(seconds for _, seconds in shots):.0f} seconds, {os.path.getsize(film)} bytes')
