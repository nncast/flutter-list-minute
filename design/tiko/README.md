# TIKO's faces in Aseprite

Open these in [Aseprite](https://www.aseprite.org/) to edit TIKO.

- `TIKO_all_faces.aseprite`: every face in one file, one frame per face, each frame tagged with its name. The **body** cel (outline, antenna, feet) is linked across frames, so changing the body changes every face.
- `<face>.aseprite`: one file per face (front, happy, chad, smug, proud, raised_brow, wtf, disappointed), same as the PNG in `assets/tiko/`.

Each file has two layers: **body** and **face**. Draw on **face** and you can't break the outline by accident. The palette is TIKO's colours: ink, white, grey, antenna red, blush pink, tear blue, yellow and vein red.

The files are at TIKO's real pixel size (each pixel here is a 3 × 3 block in the app).

## Putting an edited face back in the app

1. In Aseprite: **File → Export As…**, choose PNG, set **Resize** to **300%**.
2. Save it over `assets/tiko/<face>.png`. For the all-faces file, export one frame at a time and keep the tag name as the file name.
3. Run `flutter run`.

`split_user.py` rebuilds the one-per-face files from the all-faces file: `python3 split_user.py design/tiko/TIKO_all_faces.aseprite design/tiko`. The tags `raised brow` and `dissapointed` are saved as `raised_brow` and `disappointed`.
