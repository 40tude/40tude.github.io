# refresh-article lessons

What past runs taught and `checklist.md` does not say yet. Each entry is an action, followed by
the article(s) it comes from. Keep it short: merge a new case into an existing entry when one
fits, and delete an entry once it is in `checklist.md`.

## Content checks

* **Proof based on a figure**: check what each axis carries before reading the algebra. `y` was
  the cost on the curve and the position in the formula. (gradient-descent)
* **Client/server articles**: check the direction of every send/receive in the prose against the
  code. (architecture-rt-cvi)

## Form checks

* **Code blocks**: remove the HTML tags left by WordPress (`<b>`, `<i>`, `<br>`), they render
  literally. Review by hand every language tag added by a script, and the old ones: assembly is
  often tagged `bash`. (architecture-rt-cvi, crible-eratosthene)
* **Commented copy of a video embed** next to the active one: compare their `start` and report a
  difference. (50-percent-dev)
* **`### Note` in the moto WordPress imports** often covers only its first paragraph, the story
  goes on below it. Flag it in the issue, do not restructure. (rsv4-001)

## Working method

* Run `separators.py` first, then write the replacements against its output: it adds a blank
  line after `{: .no_toc }`, so replacements prepared before may not match. (sos-2-ep0)
* Write throwaway scripts with the Write tool, not a Bash heredoc, which can trip the `rm` safety
  check. (power-laws)
* Alts written recently after viewing each image: captions may be written from alt + context,
  without viewing every image again. (author)
