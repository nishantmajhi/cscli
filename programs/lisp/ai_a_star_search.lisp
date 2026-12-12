;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 3.4: Informed Search - Greedy Best-First and A* on the Romania map
;;;; Both use a priority queue ordered by an evaluation function:
;;;; greedy uses f = h (straight-line distance), A* uses f = g + h and so
;;;; finds the optimal route.
;;;; Run: sbcl --script ai_a_star_search.lisp

(defparameter *roads*
  '((arad zerind 75) (arad sibiu 140) (arad timisoara 118) (zerind oradea 71)
    (oradea sibiu 151) (timisoara lugoj 111) (lugoj mehadia 70) (mehadia drobeta 75)
    (drobeta craiova 120) (craiova rimnicu 146) (craiova pitesti 138)
    (sibiu fagaras 99) (sibiu rimnicu 80) (rimnicu pitesti 97)
    (fagaras bucharest 211) (pitesti bucharest 101) (bucharest giurgiu 90)
    (bucharest urziceni 85)))

(defparameter *h*                      ; straight-line distance to Bucharest
  '((arad . 366) (bucharest . 0) (craiova . 160) (drobeta . 242) (fagaras . 176)
    (giurgiu . 77) (lugoj . 244) (mehadia . 241) (oradea . 380) (pitesti . 100)
    (rimnicu . 193) (sibiu . 253) (timisoara . 329) (urziceni . 80) (zerind . 374)))

(defun h (city) (cdr (assoc city *h*)))

(defun successors (city)
  (loop for (a b d) in *roads*
        when (eq a city) collect (cons b d)
        when (eq b city) collect (cons a d)))

;; Frontier entries: (f g path)
(defun best-first (start goal f-fn name)
  (format t "~a from ~a to ~a~%" name start goal)
  (let ((frontier (list (list (funcall f-fn 0 start) 0 (list start))))
        (closed '()))
    (loop while frontier do
      (setf frontier (sort frontier #'< :key #'first))
      (destructuring-bind (f g path) (pop frontier)
        (let ((city (first path)))
          (unless (member city closed)
            (format t "  expand ~12a g = ~4a h = ~4a f = ~a~%" city g (h city) f)
            (when (eq city goal)
              (format t "  path ~a, cost ~a km~%~%" (reverse path) g)
              (return-from best-first g))
            (push city closed)
            (loop for (next . d) in (successors city)
                  unless (member next closed)
                    do (let ((g2 (+ g d)))
                         (push (list (funcall f-fn g2 next) g2 (cons next path)) frontier)))))))))

(best-first 'arad 'bucharest (lambda (g c) (declare (ignore g)) (h c)) "Greedy best-first")
(best-first 'arad 'bucharest (lambda (g c) (+ g (h c))) "A* search")
