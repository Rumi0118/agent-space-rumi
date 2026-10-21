import json, os, shutil, subprocess, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT_DIR = os.path.join(HERE, "..", "script")
SCRIPT = os.path.join(SCRIPT_DIR, "reverify.py")
FAKE = os.path.join(HERE, "fixture", "nas", "fake_ssh.py")


def item(check, cond):
    return "# t\n\n```reverify\ncheck: %s\nstill-true-if: %s\n```\n" % (check, cond)


class NasTest(unittest.TestCase):
    def setUp(self):
        self.work = tempfile.mkdtemp(prefix="nas")
        self.root = os.path.join(self.work, "nas")
        os.makedirs(os.path.join(self.root, "d"))
        with open(os.path.join(self.root, "d", "a.txt"), "w") as fh:
            fh.write("alpha beta\n")
        os.makedirs(os.path.join(self.root, "repo"))
        subprocess.run(["git", "init", "-q", os.path.join(self.root, "repo")], check=True)
        self.log = os.path.join(self.work, "ssh.log")
        self.items = os.path.join(self.work, "items")
        os.makedirs(self.items)

    def tearDown(self):
        shutil.rmtree(self.work, ignore_errors=True)

    def run_item(self, text, fail=False, extra_env=None):
        with open(os.path.join(self.items, "todo-x.md"), "w") as fh:
            fh.write(text)
        env = dict(os.environ)
        env["REVERIFY_SSH_ARGV"] = json.dumps([sys.executable, "-I", FAKE])
        env["NAS_FAKE_ROOT"] = self.root
        env["NAS_FAKE_LOG"] = self.log
        env.pop("NAS_FAKE_FAIL", None)
        if fail:
            env["NAS_FAKE_FAIL"] = "1"
        if extra_env:
            env.update(extra_env)
        p = subprocess.run([sys.executable, "-I", SCRIPT, self.items], env=env,
                           stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                           stderr=subprocess.PIPE, timeout=120)
        row = p.stdout.decode().strip().split("\t")
        return row[0], (row[2] if len(row) > 2 else "")

    def calls(self):
        if not os.path.exists(self.log):
            return []
        with open(self.log) as fh:
            return [json.loads(l) for l in fh.read().splitlines()]

    def test_contains_still_true(self):
        r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", "contains alpha"))
        self.assertEqual(r, "STILL-TRUE")

    def test_contains_false_resolved(self):
        r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", "contains gamma"))
        self.assertEqual(r, "RESOLVED")

    def test_not_contains(self):
        r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", "not-contains gamma"))
        self.assertEqual(r, "STILL-TRUE")
        r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", "not-contains alpha"))
        self.assertEqual(r, "RESOLVED")

    def test_not_contains_local(self):
        w = os.path.join(self.work, "loc.txt")
        with open(w, "w") as fh:
            fh.write("zzz\n")
        r, _ = self.run_item(item("cat " + w.replace("\\", "/"), "not-contains qqq"))
        self.assertEqual(r, "STILL-TRUE")

    def test_empty_not_contains_text_is_error(self):
        r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", "not-contains "))
        self.assertEqual(r, "ERROR")

    def test_git_dash_c(self):
        r, _ = self.run_item(item("nas git -C /home/jenkins/repo status --short", "empty"))
        self.assertEqual(r, "STILL-TRUE")

    def test_missing_path_is_error(self):
        r, _ = self.run_item(item("nas cat /home/jenkins/d/none.txt", "contains alpha"))
        self.assertEqual(r, "ERROR")

    def test_ssh_failure_always_error(self):
        for cond in ("exit0", "exit-nonzero", "empty", "not-contains zz"):
            r, _ = self.run_item(item("nas cat /home/jenkins/d/a.txt", cond), fail=True)
            self.assertEqual(r, "ERROR", cond)

    def test_rejections_make_no_ssh_call(self):
        bad = [
            "nas ps aux",
            "nas cat d/a.txt",
            "nas cat ~/a.txt",
            "nas cat /home/jenkins/../etc/passwd",
            "nas cat /etc/passwd",
            "nas cat /home/jenkins/d/a.txt > /home/jenkins/d/b.txt",
            "nas nas cat /home/jenkins/d/a.txt",
            "nas",
            "nas cat /home/jenkins/d/a.txt; ls /home/jenkins",
            "nas git -C /home/jenkins/repo push",
        ]
        for c in bad:
            r, _ = self.run_item(item(c, "nonempty"))
            self.assertEqual(r, "ERROR", c)
        self.assertEqual(self.calls(), [])

    def test_fixed_host_port_and_quoting(self):
        self.run_item(item("nas cat /home/jenkins/d/a.txt", "nonempty"))
        argv = self.calls()[0]
        self.assertIn("-p", argv)
        self.assertEqual(argv[argv.index("-p") + 1], "23231")
        self.assertIn("root@rumi725p.synology.me", argv)
        self.assertIn("BatchMode=yes", argv)
        self.assertEqual(argv[-1], "cat /home/jenkins/d/a.txt")

    def test_env_override(self):
        self.run_item(item("nas cat /home/jenkins/d/a.txt", "nonempty"),
                      extra_env={"REVERIFY_NAS_HOST": "u@h.example", "REVERIFY_NAS_PORT": "2200"})
        argv = self.calls()[0]
        self.assertEqual(argv[argv.index("-p") + 1], "2200")
        self.assertIn("u@h.example", argv)

    def test_nas_in_gate(self):
        sys.path.insert(0, SCRIPT_DIR)
        import reverify
        self.assertEqual(reverify.command_allowed("nas cat /home/jenkins/x"), "")
        self.assertNotEqual(reverify.command_allowed("nas cat /etc/x"), "")


if __name__ == "__main__":
    unittest.main()
