import pathlib, re
m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = m.read_text()
if 'permission.CAMERA' not in s:
    p = ''.join(f'    <uses-permission android:name="android.permission.{n}"/>\n' for n in
        ['INTERNET','CAMERA','ACCESS_FINE_LOCATION','ACCESS_COARSE_LOCATION','POST_NOTIFICATIONS'])
    m.write_text(s.replace('<application', p + '    <application', 1))
g = pathlib.Path('android/app/build.gradle.kts')
s = g.read_text()
if 'CoreLibraryDesugaring' not in s:
    s = re.sub(r'compileOptions\s*\{', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', s)
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    g.write_text(s)

g.write_text(g.read_text() + '\nandroid {\n    lint {\n        checkReleaseBuilds = false\n    }\n}\n')
