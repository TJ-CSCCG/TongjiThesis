-- l3build configuration: regression tests of the class interface. l3build
-- runs in the folder that holds build.lua, so run it here, in test/:
--   l3build check            run every test in testfiles/ on each engine
--   l3build check <test>     run one test
--   l3build save <test>      write testfiles/<test>.tlg from the current output
-- Each testfiles/<test>.lvt pins one interface contract; testfiles/support/
-- holds the shared preamble (tjtest.tex). Output goes to test/build/.

module = "tongjithesis"

-- The class and every file it \input's at runtime, copied flat into the test
-- directory as they are installed on CTAN.
sourcefiledir = "../style"
sourcefiles   = {"tongjithesis.cls", "tongjithesis.cfg", "*.def", "font/*.def"}
installfiles  = {"*.cls", "*.cfg", "*.def"}
unpackfiles   = {}

testfiledir  = "testfiles"
-- testfiles/crossref/ holds the tests that need a second run (config-crossref.lua).
checkconfigs = {"build", "config-crossref"}
checkengines = {"xetex", "luatex"}
stdengine    = "xetex"
checkruns    = 1

-- The version that release-please writes into \ProvidesClass changes with
-- every release, so the tests read it as "v...". Register allocations change
-- whenever the class adds one, and luaotfload reports the state of its font
-- cache while fontset=auto looks fonts up; neither is part of the interface.
function normalize_log_hook(line)
  line = line:gsub("([Tt]ongji[Tt]hesis) v%d+%.%d+%.%d+", "%1 v...")
  if line:match("^\\[^=]+=\\%a+%.%.%.$") or line:match("^luaotfload |") then
    return ""
  end
  return line
end
