# parse-spec.awk: read one OpenSpec markdown spec (main spec or delta spec) and
# print one tab-separated record per fact. Used by preflight.sh. POSIX awk.
#
# Records:
#   SECTION  <line> <name>                         every "## " heading
#   REQ      <line> <section> <name> <shall 0/1> <scenarios> <desc-chars> <reason 0/1> <migration 0/1> <weak-scenarios>
#   SCEN     <line> <section> <req-name> <scenario-name>
#   RENAME   <line> <from> <to>
#   PURPOSE  <line> <chars> <placeholder 0/1>
#   ERR      <line> <message>                      structural errors
#   WARN     <line> <message>
# Text inside ``` fences is ignored. Names are trimmed with inner spaces collapsed.

function norm(s) { gsub(/[ \t]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }

function flush_scen() {
  if (scen_open) {
    if (!(scen_when && scen_then)) weak++
    scen_open = 0
  }
}

function flush_req() {
  flush_scen()
  if (req_name != "") {
    printf "REQ\t%d\t%s\t%s\t%d\t%d\t%d\t%d\t%d\t%d\n", req_line, section, req_name, shall, nscen, desclen, reason, migration, weak
  }
  req_name = ""; in_desc = 0
}

function flush_purpose() {
  if (in_purpose) {
    t = norm(purpose_text)
    ph = (t ~ /^TBD/ || t ~ /^TODO/ || t ~ /Update Purpose after archive/) ? 1 : 0
    printf "PURPOSE\t%d\t%d\t%d\n", purpose_line, length(t), ph
    in_purpose = 0
  }
}

BEGIN { section = ""; req_name = ""; fence = 0; pending_from = ""; FS = "\n" }

{
  sub(/\r$/, "")
  line = $0
}

line ~ /^[ \t]*```/ { fence = !fence; if (req_name != "" && in_desc) desclen += length(line); next }
fence { if (req_name != "" && in_desc) desclen += length(line); next }

line ~ /^## / {
  flush_req(); flush_purpose()
  if (pending_from != "") { printf "ERR\t%d\tRENAMED FROM \"%s\" has no TO line after it\n", pending_line, pending_from; pending_from = "" }
  section = norm(substr(line, 4))
  printf "SECTION\t%d\t%s\n", NR, section
  if (section == "Purpose") { in_purpose = 1; purpose_line = NR; purpose_text = "" }
  next
}

line ~ /^### Requirement:/ {
  flush_req()
  req_name = norm(substr(line, length("### Requirement:") + 1)); req_line = NR
  shall = 0; nscen = 0; desclen = 0; reason = 0; migration = 0; weak = 0; in_desc = 1
  if (section != "Requirements" && section !~ /^(ADDED|MODIFIED|REMOVED) Requirements$/)
    printf "ERR\t%d\trequirement \"%s\" is outside a Requirements section (under \"## %s\")\n", NR, req_name, section
  next
}

line ~ /^#### Scenario:/ {
  if (req_name == "") { printf "ERR\t%d\tscenario outside any requirement\n", NR; next }
  flush_scen()
  nscen++; scen_open = 1; scen_when = 0; scen_then = 0; in_desc = 0
  printf "SCEN\t%d\t%s\t%s\t%s\n", NR, section, req_name, norm(substr(line, length("#### Scenario:") + 1))
  next
}

line ~ /^###? *Scenario:/ || line ~ /^[-*] \*\*Scenario/ {
  printf "ERR\t%d\tscenario must be a level-4 heading \"#### Scenario: <name>\"\n", NR; next
}

line ~ /^### / {
  flush_req()
  if (section ~ /Requirements$/) printf "ERR\t%d\tunexpected heading inside %s: %s\n", NR, section, line
  next
}

line ~ /^# / { flush_req(); flush_purpose(); next }

{
  if (in_purpose) { purpose_text = purpose_text " " line }
  if (section == "RENAMED Requirements") {
    if (line ~ /^[ \t]*[-*+]?[ \t]*FROM:/) {
      if (pending_from != "") printf "ERR\t%d\tRENAMED FROM \"%s\" has no TO line after it\n", pending_line, pending_from
      v = line; sub(/^[ \t]*[-*+]?[ \t]*FROM:[ \t]*`?###[ \t]*Requirement:[ \t]*/, "", v); sub(/`?[ \t]*$/, "", v)
      pending_from = norm(v); pending_line = NR
    } else if (line ~ /^[ \t]*[-*+]?[ \t]*TO:/) {
      v = line; sub(/^[ \t]*[-*+]?[ \t]*TO:[ \t]*`?###[ \t]*Requirement:[ \t]*/, "", v); sub(/`?[ \t]*$/, "", v)
      if (pending_from == "") printf "ERR\t%d\tRENAMED TO \"%s\" has no FROM line before it\n", NR, norm(v)
      else { printf "RENAME\t%d\t%s\t%s\n", pending_line, pending_from, norm(v); pending_from = "" }
    } else if (line !~ /^[ \t]*$/ && pending_from != "") {
      printf "ERR\t%d\tRENAMED FROM \"%s\" must be followed immediately by its TO line\n", pending_line, pending_from
      pending_from = ""
    }
  }
  if (req_name != "") {
    if (in_desc) {
      if (line ~ /SHALL|MUST/) shall = 1
      t = line; gsub(/^[ \t]+|[ \t]+$/, "", t); desclen += length(t)
    }
    if (line ~ /\*\*Reason\*\*/) reason = 1
    if (line ~ /\*\*Migration\*\*/) migration = 1
    if (scen_open) {
      if (line ~ /\*\*(WHEN|GIVEN)\*\*/) scen_when = 1
      if (line ~ /\*\*THEN\*\*/) scen_then = 1
    }
  }
}

END {
  flush_req(); flush_purpose()
  if (pending_from != "") printf "ERR\t%d\tRENAMED FROM \"%s\" has no TO line after it\n", pending_line, pending_from
  if (fence) printf "WARN\t%d\tunclosed ``` code fence\n", NR
}
