-- l3build configuration of the tests in testfiles/crossref/: documents whose
-- \cref and \ref read labels from the .aux file of an earlier run, so each is
-- typeset twice. Everything else comes from build.lua.
testfiledir = "testfiles/crossref"
-- "./" because l3build resets a testsuppdir that equals "testfiles/support"
-- to the support folder of this config's own testfiledir.
testsuppdir = "./testfiles/support"
checkruns   = 2
-- The references are macros, the same under both engines, and the boxes they are
-- shown in list a word per line under XeTeX but a glyph per line under LuaTeX.
checkengines = {"xetex"}
