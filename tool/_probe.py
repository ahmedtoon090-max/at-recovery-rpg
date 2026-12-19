from PIL import Image
import glob
for f in glob.glob('assets/art/*.png')+glob.glob(r'C:\Users\ahmed\.gemini\antigravity\brain\d1ca2814-bca0-47e4-9dd1-a2d70648783a\*.jpg'):
    im=Image.open(f); print(f,im.size,im.mode)
