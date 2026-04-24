# What it does

Reads each <page> from the MediaWiki export XML.
Uses `<title>` as the path basis.
Splits title by / into folders (HPL2/AMFP/Intro -> HPL2\AMFP\Intro.md).
Replaces Windows-invalid filename/path characters with - (including / at segment level and chars like :).
Writes `<revision><text>` content into the .md file.
Handles sanitized name collisions by appending __dupN.

Run it like this:

```ps
.\mediawiki_export_to_md.ps1 `
  -InputXml "c:\Users\RomBe\Downloads\Frictional+Wiki-20260424001553.xml" `
  -OutputDir ".\wiki-md"
  ```


## Optional overwrite mode:
```ps
.\mediawiki_export_to_md.ps1 -InputXml "c:\Users\RomBe\Downloads\Frictional+Wiki-202604240
```