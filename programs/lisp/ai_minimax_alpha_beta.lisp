;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 3.5: Game playing - Minimax and Alpha-Beta pruning (Tic-Tac-Toe)
;;;; The board is a vector of 9 cells (X, O or NIL). Both algorithms choose
;;;; the same moves; alpha-beta examines far fewer positions. The demo
;;;; plays a full game computer vs computer from the empty board.
;;;; Run: sbcl --script ai_minimax_alpha_beta.lisp

(defparameter *lines* '((0 1 2) (3 4 5) (6 7 8) (0 3 6) (1 4 7) (2 5 8) (0 4 8) (2 4 6)))
(defvar *nodes* 0)

(defun winner (b)
  (loop for (i j k) in *lines*
        when (and (aref b i) (eq (aref b i) (aref b j)) (eq (aref b i) (aref b k)))
          return (aref b i)))
(defun moves (b) (loop for i below 9 unless (aref b i) collect i))
(defun other (p) (if (eq p 'x) 'o 'x))
(defun play (b i p) (let ((c (copy-seq b))) (setf (aref c i) p) c))

;; Score from X's point of view: +10 win (sooner is better), -10 loss, 0 draw
(defun terminal-score (b depth)
  (let ((w (winner b)))
    (cond ((eq w 'x) (- 10 depth)) ((eq w 'o) (- depth 10))
          ((null (moves b)) 0))))

(defun minimax (b p depth)
  (incf *nodes*)
  (or (terminal-score b depth)
      (let ((vals (mapcar (lambda (m) (minimax (play b m p) (other p) (1+ depth))) (moves b))))
        (if (eq p 'x) (reduce #'max vals) (reduce #'min vals)))))

(defun alphabeta (b p depth alpha beta)
  (incf *nodes*)
  (let ((ts (terminal-score b depth)))
    (when ts (return-from alphabeta ts)))
  (if (eq p 'x)
      (let ((v -100))
        (dolist (m (moves b) v)
          (setf v (max v (alphabeta (play b m p) 'o (1+ depth) alpha beta))
                alpha (max alpha v))
          (when (>= alpha beta) (return v))))          ; beta cut-off
      (let ((v 100))
        (dolist (m (moves b) v)
          (setf v (min v (alphabeta (play b m p) 'x (1+ depth) alpha beta))
                beta (min beta v))
          (when (>= alpha beta) (return v))))))        ; alpha cut-off

(defun best-move (b p search)
  (let ((best nil) (best-v nil))
    (dolist (m (moves b))
      (let ((v (if (eq search :minimax)
                   (minimax (play b m p) (other p) 1)
                   (alphabeta (play b m p) (other p) 1 -100 100))))
        (when (or (null best-v) (if (eq p 'x) (> v best-v) (< v best-v)))
          (setf best m best-v v))))
    (values best best-v)))

(defun show (b)
  (loop for r below 3 do
    (format t "   ~{~a~^ | ~}~%" (loop for c below 3 collect (or (aref b (+ (* 3 r) c)) " ")))))

;; Compare the two searches on the empty board
(dolist (s '(:minimax :alphabeta))
  (setf *nodes* 0)
  (multiple-value-bind (m v) (best-move (make-array 9 :initial-element nil) 'x s)
    (format t "~10a best first move = cell ~a, value ~a, positions searched = ~a~%" s m v *nodes*)))

(format t "~%Alpha-beta vs alpha-beta, full game:~%")
(let ((b (make-array 9 :initial-element nil)) (p 'x))
  (loop until (or (winner b) (null (moves b))) do
    (let ((m (best-move b p :alphabeta)))
      (setf b (play b m p))
      (format t "~a plays cell ~a~%" p m)
      (show b)
      (setf p (other p))))
  (format t "Result: ~a~%" (or (winner b) "draw (perfect play)")))
