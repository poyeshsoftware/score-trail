# Score Trail

When two players finish level, show the individual contributions that
produced a tie break. This dependency-free Common Lisp library accepts
played games and computes exact rational results. It has no network code.

## Load and check

From the checkout run sbcl --script check.lisp to compile via ASDF and
exercise wins, draws, ties, repeat opponents and invalid data. In a REPL:

~~~lisp
(require :asdf)
(asdf:load-asd (truename "score-trail.asd"))
(asdf:load-system "score-trail")
~~~

## 1. Enter a three-player event

~~~lisp
(defparameter *games* '(("A" "B" 1) ("B" "C" 1/2) ("C" "A" 0)))
(score-trail:standings *games*)
~~~

Each list gives two distinct case-sensitive string identifiers and points
earned by the first. Use exactly 0, 1/2 or 1. A wins twice. B and C share
half a point each. This is the common win/draw/loss convention used in
[chess](https://boardgammon.com/chess/). A floating 0.5 is rejected so the
entire report stays exact.

## 2. Answer a tie-break question

~~~lisp
(score-trail:explain-score *games* "B")
~~~

B's opponents scored 2 and 1/2. Their sum (Buchholz) is 5/2. Multiplying
each opponent's score by the points earned against them gives zero for the
loss and 1/4 for the draw. Their sum is B's Sonneborn-Berger score.
The returned property lists follow game order. Unknown players raise an
error, which helps catch misspelled IDs.

## 3. Handle a return match

~~~lisp
(score-trail:standings '(("A" "B" 1) ("B" "A" 1)))
~~~

Both finish on one point, two Buchholz points and one SB point. A appears
first only because it appeared first in the input. Repeated opponents count
once per game. For a [backgammon league](https://boardgammon.com/), enter
one result per completed match. Do not enter the raw match score or cube value.

## Scope

Sort order is descending points, Buchholz, SB, then stable first appearance.
No automatic ranking numbers are assigned. Omit unplayed games. This simple
played-games convention does not adjust for byes, withdrawals, tied ranks
or federation-specific regulations. Recompute after any correction because
one changed result affects multiple opponents. Space is linear in games and
players. Sorting adds O(players log players) work on typical implementations.

MIT license. Examples are synthetic. Poyesh Software maintains both linked sites.
