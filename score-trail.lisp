(defpackage #:score-trail
  (:use #:cl)
  (:export #:standings #:explain-score))
(in-package #:score-trail)

(defun index-games (games)
  "Return scores, opponent histories and first-seen order."
  (let ((scores (make-hash-table :test 'equal))
        (history (make-hash-table :test 'equal))
        (players nil))
    (flet ((record (a b s)
             (unless (gethash a scores) (push a players))
             (incf (gethash a scores 0) s)
             (push (list b s) (gethash a history))))
      (loop for (a b result) in games for row in games do
        (unless (and (= 3 (length row)) (stringp a) (stringp b)
                     (plusp (length a)) (plusp (length b))
                     (not (equal a b)) (member result '(0 1/2 1)))
          (error "Expected distinct player strings and exact result: ~S" row))
        (record a b result)
        (record b a (- 1 result))))
    (values scores history (nreverse players))))

(defun audit (p scores history)
  (loop for (opponent points) in (reverse (gethash p history))
        for total = (gethash opponent scores)
        collect (list :opponent opponent :earned points
                      :buchholz total :sb (* points total))))

(defun explain-score (games player)
  "Explain each opponent contribution to PLAYER's two tie breaks."
  (multiple-value-bind (scores history) (index-games games)
    (unless (gethash player scores) (error "Unknown player: ~S" player))
    (audit player scores history)))

(defun higher-p (a b)
  (loop for key in '(:points :buchholz :sb)
        for x = (getf a key) for y = (getf b key)
        unless (= x y) return (> x y)))

(defun standings (games)
  "Sort by points, Buchholz, then Sonneborn-Berger. Keep input order for ties."
  (multiple-value-bind (scores history players) (index-games games)
    (stable-sort
     (loop for p in players for items = (audit p scores history)
           collect (list :player p :points (gethash p scores)
                         :played (length items)
                         :buchholz (loop for item in items sum (getf item :buchholz))
                         :sb (loop for item in items sum (getf item :sb))))
     #'higher-p)))
