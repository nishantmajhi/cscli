;;;; Course: CSC385 Cognitive Science
;;;; Unit 2: Theory of Computation and Algorithms - Turing machines
;;;; A Turing machine simulator: a tape, a read/write head, a state and a
;;;; transition table (state symbol) -> (new-symbol move new-state).
;;;; Machines: binary increment, unary addition, and a palindrome checker -
;;;; the formal model behind the "computer model of the mind".
;;;; Run: sbcl --script cog_turing_machine.lisp

(defun run-tm (name rules input &key (start 'q0) (accept '(halt accept)) (blank '_) (max-steps 1000) trace)
  "RULES: list of ((state symbol) new-symbol move new-state), move is L, R or N."
  (let ((tape (make-hash-table)) (head 0) (state start) (steps 0))
    (loop for c across input for i from 0 do (setf (gethash i tape) (intern (string-upcase (string c)))))
    (flet ((tape-string ()
             (let* ((keys (loop for k being the hash-keys of tape collect k))
                    (lo (min head (reduce #'min keys :initial-value 0)))
                    (hi (max head (reduce #'max keys :initial-value 0))))
               (with-output-to-string (s)
                 (loop for i from lo to hi
                       do (format s (if (= i head) "[~a]" "~a") (gethash i tape blank)))))))
      (loop
        (when trace (format t "    ~3d ~6a ~a~%" steps state (tape-string)))
        (when (member state accept) (return))
        (let ((rule (find (list state (gethash head tape blank)) rules :key #'first :test #'equal)))
          (unless rule (setf state 'reject) (return))
          (destructuring-bind (key sym move new) rule
            (declare (ignore key))
            (setf (gethash head tape) sym state new)
            (case move (l (decf head)) (r (incf head)))))
        (when (> (incf steps) max-steps) (setf state 'timeout) (return)))
      (format t "~a on ~s: final state ~a after ~a steps, tape ~a~%"
              name input state steps (string-downcase (remove #\_ (remove #\[ (remove #\] (tape-string)))))))
    state))

;;; 1. Binary increment: move to the right end, then add 1 with carry
(defparameter *increment*
  '(((q0 |0|) |0| r q0) ((q0 |1|) |1| r q0) ((q0 _) _ l q1)
    ((q1 |1|) |0| l q1) ((q1 |0|) |1| n halt) ((q1 _) |1| n halt)))

;;; 2. Unary addition: "111+11" -> "11111"
(defparameter *unary-add*
  '(((q0 |1|) |1| r q0) ((q0 +) |1| r q1)
    ((q1 |1|) |1| r q1) ((q1 _) _ l q2)
    ((q2 |1|) _ n halt)))

;;; 3. Palindromes over {a, b}: cross off matching ends
(defparameter *palindrome*
  '(((q0 a) _ r qa) ((q0 b) _ r qb) ((q0 _) _ n accept)
    ((qa a) a r qa) ((qa b) b r qa) ((qa _) _ l qa2)
    ((qb a) a r qb) ((qb b) b r qb) ((qb _) _ l qb2)
    ((qa2 a) _ l back) ((qa2 _) _ n accept)
    ((qb2 b) _ l back) ((qb2 _) _ n accept)
    ((back a) a l back) ((back b) b l back) ((back _) _ r q0)))

(format t "Binary increment, traced:~%")
(run-tm "increment" *increment* "1011" :trace t)
(run-tm "increment" *increment* "111")
(format t "~%Unary addition:~%")
(run-tm "unary-add" *unary-add* "111+11")
(format t "~%Palindrome checker:~%")
(dolist (w '("abba" "aba" "abab" "a" "aabb"))
  (run-tm "palindrome" *palindrome* w))
