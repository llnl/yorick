/*
 * testerr.i
 * test recovery from errors and dbexit at the keyboard prompt
 */
/*
 * This file is part of yorick (https://github.com/llnl/yorick)
 * Read the accompanying LICENSE file for details.
 */

/* Both bugs tested here happen only for lines read from the keyboard,
 * one at a time, as typed by a user or sent by a front end (a Jupyter
 * kernel, pyorick).  Lines from an include file do not show them, nor
 * do lines piped in all at once (the first error discards the rest).
 * So each test runs a second yorick with a shell pipe that sends it one
 * line every 0.3 seconds.  A test passes if that yorick prints the
 * expected answer at the end, and reported neither a fatal error nor a
 * "VM idle or lost" error (a crash it survived).  The tests need a
 * POSIX shell (/bin/sh).
 *
 *   errloop: ten errors at the prompt.  Yorick used to quit on the tenth
 *     with "****FATAL**** YError looping -- quitting now", because only
 *     include-file lines reset its error loop counter, not keyboard
 *     lines (fixed in yorick/yinput.c, y_pending_stdin).
 *   dbexit:  dbexit, then code that needs a larger VM stack.  dbexit
 *     left the stack pointer one slot below the bottom, and yorick died
 *     later with SIGBUS (or SIGSEGV) when the stack grew, or reported
 *     the signal and carried on (fixed in yorick/task.c, DoTask).
 */

goofs = 0;  /* cumulative tally of errors detected */
write, "begin keyboard error recovery test...";

/* send LINES, then a line printing MARK, to a new yorick, one line at a
 * time; return string(0) if all went well, otherwise what went wrong
 * (what the child printed is left in testerr_text)
 */
func testerr_run(lines, mark)
{
  extern testerr_text;
  local f;
  f = create(testerr_in);
  write, f, format="%s\n", grow(lines, "write, \""+mark+"\";");
  close, f;
  system, "while IFS= read -r l; do printf '%s\\n' \"$l\"; sleep 0.3; done <"+
    testerr_in+" | \""+testerr_exe+"\" -q >"+testerr_out+" 2>&1";
  f = open(testerr_out, "r", 1);
  testerr_text = f? rdline(f, 10000) : [];
  if (f) close, f;
  remove, testerr_in;
  remove, testerr_out;
  if (numberof(testerr_text)) testerr_text = testerr_text(where(testerr_text));
  if (anyof(strmatch(testerr_text, "FATAL")))
    return "yorick quit on a fatal error";
  if (anyof(strmatch(testerr_text, "(VM idle or lost)")))
    return "yorick crashed (VM idle or lost)";
  if (noneof(strmatch(testerr_text, mark)))
    return "yorick quit or did not respond";
  return string(0);
}

func testerr_check(name, lines, mark)
{
  extern goofs;
  why = testerr_run(lines, mark);
  if (!why) return;
  goofs++;
  write, format="**FAILURE** %s test: %s\n", name, why;
  /* yorick's last words, e.g. "****FATAL**** YError looping" */
  t = testerr_text(where(strmatch(testerr_text, "FATAL") |
                         strmatch(testerr_text, "VM idle or lost")));
  if (numberof(t)) write, format="  %s\n", t(1);
}

/* ------------------------------------------------------------------------- */

testerr_exe = Y_LAUNCH + "yorick";      /* the yorick running this file */
testerr_in = "testerr_in.tmp";
testerr_out = "testerr_out.tmp";

if (!open("/bin/sh", "r", 1) || !open(testerr_exe, "r", 1)) {
  write, "  no /bin/sh, or no yorick in Y_LAUNCH: skipping these tests";
} else {
  lines = array(string, 10);
  for (i=1 ; i<=10 ; i++)
    lines(i) = swrite(format="x = testerr_nosuch%d(1);", i);
  testerr_check, "errloop", lines, "errloop_ok";

  testerr_check, "dbexit",
    ["dbexit",
     "func testerr_r(n) { if (n) return testerr_r(n-1); return 0; }",
     "x = testerr_r(2000);"],
    "dbexit_ok";
}

/* ------------------------------------------------------------------------- */

testerr_text = testerr_exe = testerr_in = testerr_out = lines = [];
write, format="end keyboard error recovery test, %d goofs\n", goofs;
