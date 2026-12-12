;;;; Course: CSC385 Cognitive Science
;;;; Unit 4: The Chinese Room Argument, the Turing Test and symbol grounding
;;;; The "room" answers questions written in a script it does not
;;;; understand by looking up symbol shapes in a rule book (pure syntax).
;;;; From outside its answers look competent; inside, the symbols are never
;;;; connected to anything in the world. The demo makes the contrast with a
;;;; grounded agent whose symbols are linked to (simulated) perceptions.
;;;; Run: sbcl --script cog_chinese_room.lisp

;; Symbols are opaque tokens; their glosses are shown only to the reader
(defparameter *glosses*
  '((sq-1 . "what") (sq-2 . "colour") (sq-3 . "sky") (sq-4 . "is") (sq-5 . "blue")
    (sq-6 . "grass") (sq-7 . "green") (sq-8 . "how-many") (sq-9 . "legs") (sq-10 . "dog")
    (sq-11 . "four") (sq-12 . "do-not-know")))

;; Rule book: IF the input string has these shapes THEN output these shapes
(defparameter *rule-book*
  '(((sq-1 sq-2 sq-4 sq-3) . (sq-3 sq-4 sq-5))
    ((sq-1 sq-2 sq-4 sq-6) . (sq-6 sq-4 sq-7))
    ((sq-8 sq-9 sq-10)     . (sq-11))))

(defun room-operator (input)
  "Searle in the room: match shapes, copy out the answer. No meaning used."
  (or (cdr (assoc input *rule-book* :test #'equal)) '(sq-12)))

(defun gloss (symbols) (format nil "~{~a~^ ~}" (mapcar (lambda (s) (cdr (assoc s *glosses*))) symbols)))

;; A grounded agent links symbols to perceptual features it can check
(defparameter *perceptions* '((sky :hue 220) (grass :hue 120) (dog :legs 4) (snow :hue nil)))
(defun hue-name (h) (cond ((null h) "white") ((< 90 h 150) "green") ((< 180 h 260) "blue") (t "other")))
(defun grounded-answer (question object)
  (let ((p (cdr (assoc object *perceptions*))))
    (case question
      (colour (if p (hue-name (getf p :hue)) "never seen it"))
      (legs (if (and p (getf p :legs)) (getf p :legs) "never seen it")))))

(format t "The Chinese Room (questions arrive as shapes):~%")
(dolist (q '((sq-1 sq-2 sq-4 sq-3) (sq-1 sq-2 sq-4 sq-6) (sq-8 sq-9 sq-10) (sq-1 sq-2 sq-4 sq-10)))
  (let ((a (room-operator q)))
    (format t "  in:  ~a~%       (reader's gloss: ~a)~%  out: ~a~%       (reader's gloss: ~a)~%"
            q (gloss q) a (gloss a))))

(format t "~%Inside the room, the only operation was EQUAL on shapes;~%")
(format t "the operator could not say what SQ-5 refers to.~%")

(format t "~%A grounded agent answers from its own perceptions:~%")
(dolist (q '((colour sky) (colour grass) (legs dog) (colour snow) (colour mars)))
  (format t "  ~(~a of ~a~)? -> ~a~%" (first q) (second q) (grounded-answer (first q) (second q))))
(format t "~%Turing-test view: both pass on the questions they cover.~%")
(format t "Searle's view: only symbol grounding (or something more) gives meaning.~%")
