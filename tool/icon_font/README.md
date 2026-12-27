# The icon font

`assets/font/icons/LavkooIcons.otf` bears the family name and the code points of Material's icon font
(`uses-material-design` is off in `pubspec.yaml` for that reason). `Icons.check_rounded` is written as in
any Flutter app and appears as a line of the LAVKOO set, in the widgets of Flutter and of the packages too.

- `icons.json`: the line (its Lucide name) and the names of `Icons` drawn by it. `fill:` before a line
  makes it solid, with what lies inside cut out.
- `make_icon_font.py`: redraws the font. How it is called stands at its head.

An icon used in `lib/` and not named in `icons.json` would appear in Material's own drawing:
`test/every_icon_is_a_line_of_the_set_test.dart` refuses it. Name it, draw the font again. After an upgrade
of Flutter draw it again as well, so that it holds the code points Flutter has added.

Lines: [Lucide](https://lucide.dev) 1.96.0, ISC licence. Font: Material Icons, Apache License 2.0. Both
texts stand in `assets/font/icons/LICENSE.txt`.
