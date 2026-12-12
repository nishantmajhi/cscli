;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 4.2: Knowledge Representation - semantic nets and frames in LISP
;;;; Nodes are symbols; arcs are stored on their property lists (ISA,
;;;; INSTANCE, and attribute slots). GET-VALUE climbs ISA links for
;;;; inheritance; a local value overrides an inherited one (exceptions).
;;;; Run: sbcl --script ai_semantic_network.lisp

(defmacro defnode (name &rest slots)
  `(progn (setf (symbol-plist ',name) nil)
          (loop for (k v) on ',slots by #'cddr do (setf (get ',name k) v))
          ',name))

(defnode animal  breathes yes skin yes)
(defnode bird    isa animal covering feathers flies yes legs 2)
(defnode mammal  isa animal covering fur legs 4 milk yes)
(defnode penguin isa bird flies no habitat antarctica)
(defnode canary  isa bird colour yellow sings yes)
(defnode bat     isa mammal flies yes legs 2)
(defnode tweety  instance canary owner hari)
(defnode pingu   instance penguin)
(defnode bruce   instance bat)

(defun parent (node) (or (get node 'instance) (get node 'isa)))

(defun get-value (node slot)
  "Look for SLOT locally, then up the hierarchy. Returns value and where found."
  (loop for n = node then (parent n)
        while n
        do (multiple-value-bind (ind val) (get-properties (symbol-plist n) (list slot))
             (when ind (return (values val n))))))

(defun isa-p (node class)
  (loop for n = node then (parent n) while n thereis (eq n class)))

(defun chain (node) (loop for n = node then (parent n) while n collect n))

(dolist (x '(tweety pingu bruce))
  (format t "~a: ~{~a~^ -> ~}~%" x (chain x))
  (dolist (slot '(flies legs covering colour habitat breathes))
    (multiple-value-bind (v where) (get-value x slot)
      (when v (format t "    ~10a = ~5a (from ~a)~%" slot v where)))))

(format t "~%Is tweety an animal? ~a~%" (isa-p 'tweety 'animal))
(format t "Is bruce a bird?     ~a~%" (isa-p 'bruce 'bird))
(format t "Which of them fly?   ~a~%"
        (remove-if-not (lambda (x) (eq (get-value x 'flies) 'yes)) '(tweety pingu bruce)))
