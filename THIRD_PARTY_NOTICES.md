# Third-party notices

STL Export PLUS adapts the STL part of **SketchUp to DXF STL Converter**
(`skp_to_dxf.rb`, last edited March 2025) by Nathan Bromham and Konrad
Shroeder, with code from the sketchup-stl project, published under the
Apache License, Version 2.0.

Adapted: the walk of the selection (faces of the groups and components with
their nested transformations), the triangulation of each face and the
conversion of the lengths to the export unit (`stl_export_plus/exporter.rb`,
`stl_export_plus/settings.rb`).

Changed: binary format added, hidden objects and objects on hidden tags
skipped, mirrored objects fixed, normals computed from the triangles, check
of the solids, placing on the ground, code moved into a module (no global
functions or variables), file written whole or not at all.

Original source: http://www.guitar-list.com/download-software/convert-sketchup-skp-files-dxf-or-stl

```
Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```
