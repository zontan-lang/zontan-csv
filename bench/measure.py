import os, re, statistics, subprocess, sys

runs, records, directory = int(sys.argv[1]), sys.argv[2], sys.argv[3]
variants = sys.argv[4:]
ops = ["parse_plain", "write_plain", "parse_quoted", "write_quoted"]
rss_unit = 1024 * 1024 if sys.platform == "darwin" else 1024
found, peaks, checks = {}, {}, {}
for name in variants:
    found[name] = {op: [] for op in ops}
    peaks[name] = []
    for _ in range(runs):
        p = subprocess.Popen([os.path.join(directory, name), records], stdout=subprocess.PIPE, env={"ZONTAN_CPUS": "1"})
        out = p.stdout.read().decode()
        _, status, usage = os.wait4(p.pid, 0)
        assert status == 0, out
        for op in ops:
            found[name][op].append(int(re.search(r"^%s (\d+) us" % op, out, re.M).group(1)))
        peaks[name].append(usage.ru_maxrss / rss_unit)
        checks[name] = re.sub(r"\d+ us", "", out)
first = variants[0]
for name in variants[1:]:
    print("checks agree: %s %s" % (name, checks[name] == checks[first]))
print("| op | " + " | ".join("%s ms" % v for v in variants) + " | " + " | ".join("%s/%s" % (v, first) for v in variants[1:]) + " |")
for op in ops:
    medians = [statistics.median(found[v][op]) / 1000 for v in variants]
    print("| %s | " % op + " | ".join("%.1f" % m for m in medians) + " | " + " | ".join("%.2fx" % (m / medians[0]) for m in medians[1:]) + " |")
print("peak RSS MB: " + ", ".join("%s %.0f" % (v, max(peaks[v])) for v in variants))
print("binary bytes: " + ", ".join("%s %d" % (v, os.path.getsize(os.path.join(directory, v))) for v in variants))
