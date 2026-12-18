;;; Encase in-CAD self-test.
;;;
;;; Load lisp\TextFramer.lsp first, then load this file, and run
;;; TEXTFRAMERTEST in a SCRATCH drawing. The test creates temporary TEXT,
;;; MTEXT, block, and frame objects, exercises the frame engine, and deletes
;;; its objects again. Do not run it in a production drawing.
;;;
;;; The command prints TEXT FRAMER SELFTEST OK when every check passes.

(setq *tf-test-pass* 0
      *tf-test-fail* 0
      *tf-test-build* "2026.12.18.1"
      *tf-test-frames* nil
      *tf-test-texts* nil
      *tf-test-extras* nil)

(defun tf-test-check (name condition)
  (if condition
    (progn
      (setq *tf-test-pass* (1+ *tf-test-pass*))
      (princ ".")
      t)
    (progn
      (setq *tf-test-fail* (1+ *tf-test-fail*))
      (princ (strcat "\n  FAIL: " name))
      nil))
)

(defun tf-test-bbox (entity / object minimum maximum result)
  (setq result nil)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
      (if (not (vl-catch-all-error-p object))
        (progn
          (setq result
            (vl-catch-all-apply 'vla-getboundingbox
              (list object 'minimum 'maximum)))
          (if (vl-catch-all-error-p result)
            (setq result nil)
            (setq result
              (list (vlax-safearray->list minimum)
                    (vlax-safearray->list maximum))))))))
  result
)

(defun tf-test-contains-p (outer inner tolerance / omin omax imin imax)
  (and outer inner
       (setq omin (car outer) omax (cadr outer)
             imin (car inner) imax (cadr inner))
       (<= (- (car omin) tolerance) (car imin))
       (<= (- (cadr omin) tolerance) (cadr imin))
       (>= (+ (car omax) tolerance) (car imax))
       (>= (+ (cadr omax) tolerance) (cadr imax)))
)

(defun tf-test-style (shape)
  ;; Use the text layer so the test never creates a layer.
  (list shape 0.35 35.0 1 256 -1.0 1 "TEXT-FRAME")
)

(defun tf-test-touch (entity / object result)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
      (if (not (vl-catch-all-error-p object))
        (vl-catch-all-apply 'vla-Update (list object)))))
  entity
)

(defun tf-test-create-text (content height / entity)
  (setq entity
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "TEXT")
          '(100 . "AcDbEntity")
          '(100 . "AcDbText")
          '(8 . "0")
          '(7 . "Standard")
          (cons 10 (list 0.0 0.0 0.0))
          (cons 40 height)
          (cons 1 content)
          '(50 . 0.0)
          '(210 0.0 0.0 1.0)))))
  (if (vl-catch-all-error-p entity) nil (tf-test-touch entity))
)

(defun tf-test-create-text-at (content height x y / entity)
  (setq entity
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "TEXT")
          '(100 . "AcDbEntity")
          '(100 . "AcDbText")
          '(8 . "0")
          '(7 . "Standard")
          (cons 10 (list x y 0.0))
          (cons 40 height)
          (cons 1 content)
          '(50 . 0.0)
          '(210 0.0 0.0 1.0)))))
  (if (vl-catch-all-error-p entity) nil (tf-test-touch entity))
)

(defun tf-test-create-mtext (content height / entity)
  (setq entity
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "MTEXT")
          '(100 . "AcDbEntity")
          '(100 . "AcDbMText")
          '(8 . "0")
          '(7 . "Standard")
          (cons 10 (list 0.0 10.0 0.0))
          (cons 40 height)
          (cons 41 60.0)
          '(71 . 1)
          (cons 1 content)
          '(50 . 0.0)
          '(210 0.0 0.0 1.0)))))
  (if (vl-catch-all-error-p entity) nil (tf-test-touch entity))
)

(defun tf-test-frame-of (text / link)
  (setq link (tf-link-parse (tf-read-xdata-string text *tf-text-app*)))
  (if link (handent (car link)) nil)
)

(defun tf-test-create-line (/ entity)
  (setq entity
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "LINE")
          '(100 . "AcDbEntity")
          '(8 . "0")
          '(100 . "AcDbLine")
          '(10 0.0 0.0 0.0)
          '(11 12.0 0.0 0.0)))))
  (if (vl-catch-all-error-p entity) nil (tf-test-touch entity))
)

(defun tf-test-move-text (text dx dy / data result)
  (if (and text (not (tf-erased-p text)))
    (progn
      (setq data (entget text)
            data (subst (cons 10 (list dx dy 0.0)) (assoc 10 data) data))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (if (not (vl-catch-all-error-p result)) (tf-test-touch text))
      result)
    nil)
)

(defun tf-test-profile-has-bulge-p (vertices / found vertex)
  (setq found nil)
  (foreach vertex vertices
    (if (> (abs (nth 2 vertex)) 1e-9)
      (setq found t)))
  found
)

(defun tf-test-link-shape (text / link)
  (setq link (tf-link-parse (tf-read-xdata-string text *tf-text-app*)))
  (if link (car (nth 1 link)) nil)
)

(defun tf-test-has-bulge-p (data / found value)
  (setq found nil)
  (foreach value data
    (if (and (= (car value) 42)
             (numberp (cdr value))
             (> (abs (cdr value)) 1e-9))
      (setq found t)))
  found
)

(defun tf-test-valid-frame-p (frame text / data text-handle entity-type)
  (setq text-handle (cdr (assoc 5 (entget text))))
  (setq data (if frame (entget frame) nil))
  (and data
       (tf-owned-frame frame text-handle)
       (setq entity-type (cdr (assoc 0 data)))
       (or
         (and (= entity-type "LWPOLYLINE")
              (numberp (cdr (assoc 90 data)))
              (> (cdr (assoc 90 data)) 2)
              (numberp (cdr (assoc 70 data)))
              (= 1 (logand 1 (cdr (assoc 70 data)))))
         (and (= entity-type "ELLIPSE")
              (numberp (cdr (assoc 40 data)))
              (> (cdr (assoc 40 data)) 0.0)
              (<= (cdr (assoc 40 data)) 1.0)
              (listp (cdr (assoc 11 data)))
              (> (distance '(0.0 0.0 0.0) (cdr (assoc 11 data))) 1e-9))
         (and (= entity-type "CIRCLE")
              (listp (cdr (assoc 10 data)))
              (numberp (cdr (assoc 40 data)))
              (> (cdr (assoc 40 data)) 0.0)))
       (equal (strcase (tf-read-xdata-string frame *tf-frame-app*))
              (strcase (strcat "F1|" text-handle))))
)

;;; ---------------------------------------------------------------------------
;;; Pure function checks
;;; ---------------------------------------------------------------------------
(defun tf-test-pure (/ style link)
  (setq style (list 5 0.4 62.5 1 3 0.33 0 "A|B"))
  (setq link (tf-link-parse (tf-link-encode "ABC123" style)))
  (tf-test-check "link handle round-trip"
    (and link (equal (car link) "ABC123")))
  (tf-test-check "link shape round-trip"
    (and link (= (car (nth 1 link)) 5)))
  (tf-test-check "link layer round-trip"
    (and link (equal (nth 7 (nth 1 link)) "A_B")))
  (tf-test-check "link amount round-trip"
    (and link (equal (nth 2 (nth 1 link)) 62.5)))
  (tf-test-check "invalid link rejected"
    (null (tf-link-parse "T1|X|99|0|0|0|256|-1|0|L")))
  (setq link (tf-link-parse (tf-link-encode "ABC123" (tf-test-style 8))))
  (tf-test-check "callout shape link round-trip"
    (and link (= (car (nth 1 link)) 8)))
  (tf-test-check "lineweight 0.09" (= (tf-dxf-lineweight 0.09) 9))
  (tf-test-check "lineweight 0.33 snaps to 35" (= (tf-dxf-lineweight 0.33) 35))
  (tf-test-check "lineweight 2.11" (= (tf-dxf-lineweight 2.11) 211))
  (tf-test-check "lineweight ByLayer" (= (tf-dxf-lineweight 0.0) -1))
  (tf-test-check "layer sanitize"
    (equal (tf-layer-sanitize "A|B") "A-B"))
  (tf-test-check "empty layer becomes default"
    (equal (tf-layer-sanitize "") "TEXT-FRAME"))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; All nine shapes on one TEXT
;;; ---------------------------------------------------------------------------
(defun tf-test-shapes (/ text shape result frame bbox text-bbox frame-data has-bulge)
  (setq text (tf-test-create-text "Encase shape test" 2.5))
  (tf-test-check "create TEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq text-bbox (tf-test-bbox text))
      (setq shape 0)
      (repeat 9
        (setq result
          (vl-catch-all-apply 'tf-apply-frame
            (list text (tf-test-style shape))))
        (tf-test-check
          (strcat "apply shape " (itoa shape))
          (and result (not (vl-catch-all-error-p result))))
        (tf-test-check
          (strcat "link shape " (itoa shape))
          (equal (tf-test-link-shape text) shape))
        (setq frame (tf-test-frame-of text))
        (tf-test-check
          (strcat "valid frame " (itoa shape))
          (tf-test-valid-frame-p frame text))
        (if frame
          (progn
            (setq *tf-test-frames* (cons frame *tf-test-frames*))
            (setq bbox (tf-test-bbox frame)
                  frame-data (entget frame)
                  has-bulge (tf-test-has-bulge-p frame-data))
            (cond
              ((= shape 0)
               (tf-test-check "rectangle uses a straight LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      (not has-bulge))))
              ((= shape 1)
               (tf-test-check "rounded rectangle uses a bulged LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      has-bulge)))
              ((= shape 2)
               (tf-test-check "chamfer uses a straight LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      (not has-bulge))))
              ((= shape 3)
               (tf-test-check "pill uses a bulged LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      has-bulge)))
              ((= shape 4)
               (tf-test-check "ellipse shape uses a native ELLIPSE"
                 (= (cdr (assoc 0 frame-data)) "ELLIPSE"))
               (tf-test-check "ellipse frame leaves spacing inside the text box"
                 (and bbox text-bbox
                      (< (car (car bbox)) (car (car text-bbox)))
                      (< (cadr (car bbox)) (cadr (car text-bbox)))
                      (> (car (cadr bbox)) (car (cadr text-bbox)))
                      (> (cadr (cadr bbox)) (cadr (cadr text-bbox))))))
              ((= shape 5)
               (tf-test-check "circle shape uses a native CIRCLE"
                 (and (= (cdr (assoc 0 frame-data)) "CIRCLE")
                      (listp (cdr (assoc 10 frame-data)))
                      (numberp (cdr (assoc 40 frame-data)))
                      (> (cdr (assoc 40 frame-data)) 0.0))))
              ((= shape 6)
               (tf-test-check "tag uses a straight LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      (not has-bulge))))
              ((= shape 7)
               (tf-test-check "cloud uses a bulged LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      has-bulge)))
              ((= shape 8)
               (tf-test-check "callout uses a seven-vertex straight LWPOLYLINE"
                 (and (= (cdr (assoc 0 frame-data)) "LWPOLYLINE")
                      (not has-bulge)
                      (= (cdr (assoc 90 frame-data)) 7)))))
            (tf-test-check
              (strcat "frame contains text " (itoa shape))
              (tf-test-contains-p bbox text-bbox 1e-4))))
        (setq shape (1+ shape))))
    )
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Text change, refresh, and removal
;;; ---------------------------------------------------------------------------
(defun tf-test-refresh (/ text frame result data bbox1 bbox2 width1 width2 height1 height2)
  (setq text (tf-test-create-text "Encase refresh" 2.5))
  (tf-test-check "create refresh TEXT"
    (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq result (tf-apply-frame text (tf-test-style 0)))
      (tf-test-check "apply refresh frame"
        (and result (not (vl-catch-all-error-p result))))
      (setq frame (tf-test-frame-of text))
      (setq bbox1 (tf-test-bbox frame))
      (if (and frame bbox1)
        (setq width1 (- (car (cadr bbox1)) (car (car bbox1)))
              height1 (- (cadr (cadr bbox1)) (cadr (car bbox1))))
        (setq width1 0.0 height1 0.0))
      (setq data (entget text))
      (setq data (subst (cons 40 5.0) (assoc 40 data) data))
      (setq data (subst (cons 1 "Encase refresh, much taller")
                        (assoc 1 data) data))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (tf-test-check "modify TEXT"
        (and result (not (vl-catch-all-error-p result))))
      (setq result (vl-catch-all-apply 'tf-refresh-text (list text)))
      (tf-test-check "refresh frame"
        (and result
             (not (vl-catch-all-error-p result))
             (not (eq result 'no-link))))
      (setq frame (tf-test-frame-of text))
      (tf-test-check "refreshed frame is valid"
        (tf-test-valid-frame-p frame text))
      (setq bbox2 (tf-test-bbox frame))
      (if (and bbox1 bbox2)
        (setq width2 (- (car (cadr bbox2)) (car (car bbox2)))
              height2 (- (cadr (cadr bbox2)) (cadr (car bbox2))))
        (setq width2 0.0 height2 0.0))
      (tf-test-check "frame grew with text"
        (and (> width2 (+ width1 1.0))
             (> height2 (+ height1 1.0))))
      (setq *tf-test-frames* (cons frame *tf-test-frames*))
      (tf-test-check "remove frame"
        (eq (tf-remove-text-frame text) t))
      (tf-test-check "removal cleared link"
        (null (tf-read-xdata-string text *tf-text-app*)))
      (tf-test-check "removal erased frame"
        (and frame (tf-erased-p frame)))
      (if (not (tf-erased-p text)) (entdel text)))
    )
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; MTEXT
;;; ---------------------------------------------------------------------------
(defun tf-test-mtext (/ text frame result bbox)
  (setq text (tf-test-create-mtext "Encase MTEXT" 2.5))
  (tf-test-check "create MTEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq bbox (tf-test-bbox text))
      (tf-test-check "MTEXT has measurable extents" bbox)
      (setq result (tf-apply-frame text (tf-test-style 1)))
      (tf-test-check "apply MTEXT frame"
        (and result (not (vl-catch-all-error-p result))))
      (if (not (and result (not (vl-catch-all-error-p result))))
        (progn
          (princ (strcat "\n  MTEXT data: "
                         (vl-princ-to-string (entget text))))
          (princ (strcat "\n  MTEXT target: "
                         (vl-princ-to-string
                           (vl-catch-all-apply 'tf-read-target
                             (list text (entget text))))))
          (princ (strcat "\n  MTEXT bbox: "
                         (vl-princ-to-string bbox)))))
      (setq frame (tf-test-frame-of text))
      (tf-test-check "MTEXT frame is valid"
        (tf-test-valid-frame-p frame text))
      (setq *tf-test-frames* (cons frame *tf-test-frames*))
      (tf-test-check "remove MTEXT frame"
        (eq (tf-remove-text-frame text) t))
      (if (not (tf-erased-p text)) (entdel text)))
    )
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Erasing a text removes its frame through the deferred erase queue
;;; ---------------------------------------------------------------------------
(defun tf-test-erase (/ text frame text-handle link link-string result)
  (setq text (tf-test-create-text "Encase erase test" 2.5))
  (tf-test-check "create erase TEXT"
    (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq result
        (vl-catch-all-apply 'tf-apply-frame
          (list text (tf-test-style 0))))
      (tf-test-check "apply erase-test frame"
        (and result (not (vl-catch-all-error-p result))))
      (setq link-string (tf-read-xdata-string text *tf-text-app*))
      (setq link (tf-link-parse link-string))
      (setq text-handle (cdr (assoc 5 (entget text))))
      (if link
        (progn
          (setq frame (handent (car link)))
          (setq *tf-test-frames* (cons frame *tf-test-frames*))
          ;; Mirror the normal apply path: cache the link before erasing.
          (tf-cache-put text-handle link-string)
          (entdel text)
          (setq *tf-pending-erase* (list (cons (car link) text-handle)))
          (tf-flush-erased)
          (tf-test-check "erased text removes frame"
            (and frame (tf-erased-p frame)))
          (tf-cache-remove text-handle))
        (tf-test-check "erased text link available" nil))
      (setq *tf-pending-erase* nil))
    )
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Extended options
;;; ---------------------------------------------------------------------------
(defun tf-test-options-equal-p (a b / result pair)
  (setq result t)
  (foreach pair a
    (if (not (equal (cdr pair) (cdr (assoc (car pair) b)) 1e-9))
      (setq result nil)))
  (and result (= (length a) (length b)))
)

(defun tf-test-options (/ style decoded link saved-extended pattern-style gradient-style
                        normalized decoded-pattern)
  (setq style (tf-style-set (tf-test-style 0) 1 0.5))
  (tf-test-check "8-field style normalizes to 9"
    (and (= (length style) 8)
         (= (length (tf-style-normalize style)) 9)))
  (setq normalized (tf-style-normalize style))
  (tf-test-check "default options are filled"
    (= (length (nth 8 normalized)) 20))
  (tf-test-check "pattern and gradient defaults"
    (and (equal (tf-opt normalized "BGPAT") "ANSI31")
         (equal (tf-opt normalized "BGSCALE") 1.0 1e-9)
         (equal (tf-opt normalized "BGANGLE") 0.0 1e-9)
         (equal (tf-opt normalized "GRADNAME") "LINEAR")))
  (tf-test-check "default padding is text-height relative"
    (equal (tf-style-padding style 10.0) '(5.0 5.0 5.0 5.0) 1e-9))
  (setq style
    (tf-style-with-options (tf-style-set (tf-test-style 0) 1 0.5)
      (tf-options-decode
        (strcat "PADMODE=1;PADL=1.5;PADR=2.5;PADT=3.5;PADB=4.5;"
                "DOUBLE=0.75;SHADOWX=1.25;SHADOWY=-0.5;LT=DASHED;LTS=2.5;"
                "TC=16711680;TRANS=40;BG=1;BGC=3;LOCK=1"))))
  (tf-test-check "absolute per-side padding"
    (equal (tf-style-padding style 10.0) '(1.5 2.5 3.5 4.5) 1e-9))
  (tf-test-check "absolute gap"
    (equal (tf-style-gap style 10.0) 0.75 1e-9))
  (tf-test-check "option lookup"
    (and (= (tf-opt style "BG") 1)
         (= (tf-opt style "BGC") 3)
         (= (tf-opt style "TC") 16711680)
         (= (tf-opt style "TRANS") 40)
         (= (tf-opt style "LOCK") 1)))
  (setq style (tf-opt-set style "PADMODE" 0))
  (tf-test-check "relative per-side padding"
    (equal (tf-style-padding style 10.0) '(15.0 25.0 35.0 45.0) 1e-9))
  (setq pattern-style
    (tf-style-with-options (tf-test-style 1)
      (tf-options-decode
        (strcat "BG=3;BGPAT=DOTS;BGSCALE=2.5;BGANGLE=45;"
                "GRADNAME=RADIAL;BGC=4"))))
  (setq decoded-pattern
    (tf-style-with-options (tf-test-style 1)
      (tf-options-decode (tf-options-encode pattern-style))))
  (tf-test-check "pattern options round-trip"
    (and (= (tf-opt pattern-style "BG") 3)
         (equal (tf-opt pattern-style "BGPAT") "DOTS")
         (equal (tf-opt pattern-style "BGSCALE") 2.5 1e-9)
         (equal (tf-opt pattern-style "BGANGLE") 45.0 1e-9)
         (equal (tf-opt pattern-style "GRADNAME") "RADIAL")
         (= (tf-opt decoded-pattern "BG") 3)
         (equal (tf-opt decoded-pattern "BGPAT") "DOTS")
         (equal (tf-opt decoded-pattern "BGSCALE") 2.5 1e-9)
         (equal (tf-opt decoded-pattern "BGANGLE") 45.0 1e-9)
         (equal (tf-opt decoded-pattern "GRADNAME") "RADIAL")))
  (setq gradient-style
    (tf-style-with-options (tf-test-style 0)
      (tf-options-decode "BG=4;BGC=2;GRADNAME=LINEAR")))
  (tf-test-check "gradient background option"
    (and (= (tf-opt gradient-style "BG") 4)
         (equal (tf-opt gradient-style "GRADNAME") "LINEAR")))
  (setq style
    (tf-style-with-options style
      (tf-options-decode
        (strcat "PADMODE=0;PADL=0.2;PADR=0.3;PADT=0.4;PADB=0.1;"
                "DOUBLE=0.5;SHADOWX=0.5;SHADOWY=-0.5;BG=1;BGC=3"))))
  (tf-test-check "unit table uses millimetres"
    (and (equal (tf-unit-mm-per 1) 25.4 1e-9)
         (equal (tf-unit-mm-per 4) 1.0 1e-9)
         (equal (tf-unit-name-for 4) "mm")))
  (tf-test-check "unit conversion identity"
    (equal (tf-unit-conversion (tf-current-unit-code)) 1.0 1e-9))
  (setq decoded (tf-style-decode (tf-style-encode style)))
  (tf-test-check "style encode/decode core"
    (and decoded
         (= (nth 0 decoded) (nth 0 style))
         (equal (nth 1 decoded) (nth 1 style) 1e-9)
         (equal (nth 7 decoded) (nth 7 style))))
  (tf-test-check "style encode/decode options"
    (tf-test-options-equal-p (nth 8 decoded) (nth 8 style)))
  (setq link (tf-link-parse (tf-link-encode "ABCD" style)))
  (tf-test-check "link keeps the .NET 10-part format"
    (and link
         (equal (car link) "ABCD")
         (null (vl-string-search "PADL=" (tf-link-encode "ABCD" style)))))
  (tf-test-check "link parse resets options to defaults"
    (= (tf-opt (nth 1 link) "BG") 0))
  (setq saved-extended *tf-extended*)
  (setq *tf-extended* nil)
  (tf-test-check "text-only target types"
    (equal (tf-target-types) "TEXT,MTEXT,ATTRIB,ATTDEF"))
  (setq *tf-extended* t)
  (tf-test-check "extended target types include tables and blocks"
    (and (vl-string-search "ACAD_TABLE" (tf-target-types))
         (vl-string-search "MULTILEADER" (tf-target-types))
         (vl-string-search "INSERT" (tf-target-types))))
  (setq *tf-extended* saved-extended)
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Auxiliary frames, fill, and option XData
;;; ---------------------------------------------------------------------------
(defun tf-test-aux (/ text style result frame handle aux outer shadow fill
                      outer-handle shadow-handle fill-handle data fill-type removed)
  (setq text (tf-test-create-text "Encase aux test" 2.5))
  (tf-test-check "create aux TEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq handle (cdr (assoc 5 (entget text))))
      (setq style
        (tf-style-with-options (tf-test-style 1)
          (tf-options-decode
            (strcat "PADMODE=0;PADL=0.2;PADR=0.3;PADT=0.4;PADB=0.1;"
                    "DOUBLE=0.5;SHADOWX=0.5;SHADOWY=-0.5;BG=1;BGC=3"))))
      (setq result (vl-catch-all-apply 'tf-apply-frame (list text style)))
      (tf-test-check "apply frame with aux options"
        (and result (not (vl-catch-all-error-p result))))
      (setq frame (tf-test-frame-of text))
      (tf-test-check "aux primary frame valid"
        (tf-test-valid-frame-p frame text))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))
      (setq aux (tf-read-aux text))
      (setq outer-handle (tf-aux-get aux "OUTER")
            shadow-handle (tf-aux-get aux "SHADOW")
            fill-handle (tf-aux-get aux "FILL"))
      (tf-test-check "outer and shadow handles stored"
        (and outer-handle shadow-handle))
      (setq outer (if outer-handle (handent outer-handle) nil)
            shadow (if shadow-handle (handent shadow-handle) nil)
            fill (if fill-handle (handent fill-handle) nil))
      (tf-test-check "outer frame ownership"
        (tf-owned-entity-by outer (strcat "F2|" handle)))
      (tf-test-check "shadow frame ownership"
        (tf-owned-entity-by shadow (strcat "F3|" handle)))
      (tf-test-check "outer frame is a closed polyline"
        (and outer
             (= (cdr (assoc 0 (entget outer))) "LWPOLYLINE")
             (= 1 (logand 1 (cdr (assoc 70 (entget outer)))))))
      (if fill
        (progn
          (setq data (entget fill))
          (setq fill-type (cdr (assoc 0 data)))
          (tf-test-check "fill entity type"
            (member fill-type '("HATCH" "WIPEOUT")))
          (tf-test-check "fill ownership"
            (tf-owned-entity-by fill (strcat "F4|" handle))))
        (princ "\n  NOTE: fill could not be created by this host; fill checks skipped."))
      (setq aux (tf-read-style text))
      (tf-test-check "options survive XData round-trip"
        (and aux
             (= (tf-opt (nth 1 aux) "BG") 1)
             (= (tf-opt (nth 1 aux) "BGC") 3)
             (equal (tf-opt (nth 1 aux) "PADL") 0.2 1e-9)))
      (tf-test-check "hide primary frame"
        (and (tf-show-hide-entity frame t)
             (= (cdr (assoc 60 (entget frame))) 1)))
      (if outer
        (tf-test-check "hide outer frame"
          (and (tf-show-hide-entity outer t)
               (= (cdr (assoc 60 (entget outer))) 1))))
      (tf-show-hide-entity frame nil)
      (if outer (tf-show-hide-entity outer nil))
      (tf-test-check "show primary frame"
        (or (null (assoc 60 (entget frame)))
            (= 0 (cdr (assoc 60 (entget frame))))))
      (setq removed (tf-remove-text-frame text))
      (tf-test-check "remove frame with aux" (eq removed t))
      (tf-test-check "aux outer erased" (and outer (tf-erased-p outer)))
      (tf-test-check "aux shadow erased" (and shadow (tf-erased-p shadow)))
      (if fill
        (tf-test-check "fill erased" (tf-erased-p fill)))
      (tf-test-check "options XData cleared"
        (null (tf-read-xdata-strings text *tf-opts-app*)))
      (tf-test-check "aux XData cleared"
        (null (tf-read-xdata-strings text *tf-aux-app*)))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Automatic framing of new text
;;; ---------------------------------------------------------------------------
(defun tf-test-auto (/ saved-auto saved-busy old new frame before-count after-count
                      auto-ok new-handle)
  (setq saved-auto *tf-auto-frame*)
  (setq old (tf-test-create-text "Encase auto old" 2.5))
  (tf-test-check "create pre-snapshot TEXT"
    (and old (not (tf-erased-p old))))
  (if old
    (progn
      (setq *tf-test-texts* (cons old *tf-test-texts*))
      (setq *tf-auto-frame* t)
      (tf-test-check "auto snapshot armed" (tf-auto-snapshot))
      (setq new (tf-test-create-text "Encase auto new" 2.5))
      (tf-test-check "create post-snapshot TEXT"
        (and new (not (tf-erased-p new))))
      (if new
        (progn
          (setq *tf-test-texts* (cons new *tf-test-texts*))
          (setq new-handle (cdr (assoc 5 (entget new))))
          (setq before-count (length *tf-auto-before*))
          (setq saved-busy *tf-busy* *tf-busy* t)
          (tf-auto-frame-new)
          (setq *tf-busy* saved-busy)
          (setq after-count
            (length (tf-handles-in-space (tf-active-space) (tf-auto-types))))
          (setq frame (tf-test-frame-of new))
          (setq auto-ok (tf-test-valid-frame-p frame new))
          (tf-test-check "auto-frame frames new text" auto-ok)
          (if (not auto-ok)
            (princ (strcat "\n  NOTE: auto-frame target " new-handle
                           ", before " (itoa before-count)
                           ", after " (itoa after-count)
                           ", frame " (if frame "created" "missing") ".")))
          (if frame
            (setq *tf-test-frames* (cons frame *tf-test-frames*)))
          (tf-test-check "auto-frame leaves old text alone"
            (null (tf-test-frame-of old)))))))
  (setq *tf-auto-frame* saved-auto
        *tf-auto-armed* nil
        *tf-auto-before* nil
        *tf-auto-space* nil)
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Orphan cleanup and link repair
;;; ---------------------------------------------------------------------------
(defun tf-test-clean (/ text frame result orphan orphan-frame)
  (setq text (tf-test-create-text "Encase clean repair" 2.5))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq result (vl-catch-all-apply 'tf-apply-frame (list text (tf-test-style 0))))
      (tf-test-check "create clean-repair frame"
        (and result (not (vl-catch-all-error-p result))))
      (setq frame (tf-test-frame-of text))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))
      (tf-erase-frame frame)
      (setq *tf-busy* t)
      (setq result (tf-clean-space (tf-active-space)))
      (setq *tf-busy* nil)
      (tf-test-check "clean repairs a missing frame"
        (and result (>= (cadr result) 1)))
      (setq frame (tf-test-frame-of text))
      (tf-test-check "repaired frame is valid"
        (tf-test-valid-frame-p frame text))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))))
  (setq orphan (tf-test-create-text "Encase clean orphan" 2.5))
  (if orphan
    (progn
      (setq result (vl-catch-all-apply 'tf-apply-frame (list orphan (tf-test-style 0))))
      (setq orphan-frame (tf-test-frame-of orphan))
      (if orphan-frame
        (setq *tf-test-frames* (cons orphan-frame *tf-test-frames*)))
      (entdel orphan)
      (setq *tf-busy* t)
      (setq result (tf-clean-space (tf-active-space)))
      (setq *tf-busy* nil)
      (tf-test-check "clean removes an orphan frame"
        (and result (>= (car result) 1)))
      (tf-test-check "orphan frame erased"
        (and orphan-frame (tf-erased-p orphan-frame)))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Attribute coverage through a block reference
;;; ---------------------------------------------------------------------------
(defun tf-test-make-attribute-block (/ name block attdef endblk)
  (setq name "TF_SELFTEST_BLOCK")
  (if (tblsearch "BLOCK" name)
    (vl-catch-all-apply 'entdel (list (tblobjname "BLOCK" name))))
  (setq block
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "BLOCK")
          '(100 . "AcDbEntity")
          '(8 . "0")
          '(100 . "AcDbBlockBegin")
          (cons 2 name)
          '(70 . 0)
          (cons 10 (list 0.0 0.0 0.0))
          (cons 3 name)
          '(1 . "")))))
  (setq attdef
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "ATTDEF")
          '(100 . "AcDbEntity")
          '(8 . "0")
          '(100 . "AcDbText")
          (cons 10 (list 0.0 0.0 0.0))
          '(40 . 2.5)
          '(1 . "TF_TEST")
          '(50 . 0.0)
          '(210 0.0 0.0 1.0)
          '(100 . "AcDbAttribute")
          '(2 . "TF_TEST")
          '(70 . 0)
          '(74 . 0)
          '(100 . "AcDbAttributeDefinition")
          '(3 . "TF_TEST")))))
  (setq endblk
    (vl-catch-all-apply 'entmakex
      (list
        (list
          '(0 . "ENDBLK")
          '(100 . "AcDbEntity")
          '(8 . "0")
          '(100 . "AcDbBlockEnd")))))
  (if (and block attdef endblk
           (not (vl-catch-all-error-p block))
           (not (vl-catch-all-error-p attdef))
           (not (vl-catch-all-error-p endblk)))
    name
    nil)
)

(defun tf-test-first-attrib (insert / entity data result done)
  (setq entity (entnext insert) done nil)
  (while (and entity (not done))
    (setq data (entget entity))
    (cond
      ((null data) (setq done t))
      ((= (cdr (assoc 0 data)) "ATTRIB")
       (setq result entity done t))
      ((= (cdr (assoc 0 data)) "SEQEND")
       (setq done t))
      (t (setq entity (entnext entity)))))
  result
)

(defun tf-test-attrib (/ name insert attrib result frame saved-attreq selection)
  (setq name (tf-test-make-attribute-block))
  (if (null name)
    (princ "\n  NOTE: attribute block creation failed; ATTDEF/ATTRIB checks skipped.")
    (progn
      (setq saved-attreq (vl-catch-all-apply 'getvar (list "ATTREQ")))
      (if (not (vl-catch-all-error-p saved-attreq))
        (setvar "ATTREQ" 1))
      (vl-catch-all-apply 'vl-cmdf
        (list "_.-INSERT" name (list 0.0 20.0 0.0) 1.0 1.0 0.0 "TF_TEST"))
      (if (and (numberp saved-attreq)
               (not (vl-catch-all-error-p saved-attreq)))
        (setvar "ATTREQ" saved-attreq))
      (setq selection
        (ssget "_X" (list (cons 0 "INSERT") (cons 2 name)
                          (cons 410 (tf-active-space)))))
      (setq insert (if selection (ssname selection 0) nil))
      (if insert
        (progn
          (setq *tf-test-extras* (cons insert *tf-test-extras*))
          (tf-test-check "attribute block insert created" t)
          (setq attrib (tf-test-first-attrib insert))
          (tf-test-check "attribute block has an ATTRIB" attrib)
          (if attrib
            (progn
              (setq *tf-test-texts* (cons attrib *tf-test-texts*))
              (setq result
                (vl-catch-all-apply 'tf-apply-frame
                  (list attrib (tf-test-style 0))))
              (tf-test-check "apply frame to ATTRIB"
                (and result (not (vl-catch-all-error-p result))))
              (setq frame (tf-test-frame-of attrib))
              (tf-test-check "ATTRIB frame is valid"
                (tf-test-valid-frame-p frame attrib))
              (if frame
                (setq *tf-test-frames* (cons frame *tf-test-frames*)))
              (setq result (tf-remove-text-frame attrib))
              (tf-test-check "remove ATTRIB frame" (eq result t))
              (tf-test-check "ATTRIB frame erased"
                (and frame (tf-erased-p frame))))))
        (princ "\n  NOTE: attribute insert could not be created; ATTDEF/ATTRIB checks skipped."))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Presets, drawing defaults, and command definitions
;;; ---------------------------------------------------------------------------
(defun tf-test-presets (/ style result)
  (tf-load-presets)
  (setq style
    (tf-style-with-options (tf-test-style 2)
      (tf-options-decode "PADMODE=1;PADL=1.5;PADR=2.5;BG=1;BGC=4")))
  (tf-test-check "preset save"
    (numberp (tf-preset-add "SELFTEST_TEMP" style)))
  (setq result (tf-preset-get "SELFTEST_TEMP"))
  (tf-test-check "preset round-trip"
    (and result
         (= (nth 0 result) 2)
         (equal (tf-opt result "PADL") 1.5 1e-9)
         (= (tf-opt result "BG") 1)))
  (tf-test-check "preset delete"
    (tf-preset-delete "SELFTEST_TEMP"))
  (tf-test-check "preset gone"
    (null (tf-preset-get "SELFTEST_TEMP")))
  (princ)
)

(defun tf-test-default (/ style saved result)
  (setq saved (tf-drawing-default-get))
  (setq style (tf-opt-set (tf-test-style 6) "SHADOWX" 1.25))
  (tf-test-check "drawing default saved"
    (tf-drawing-default-set style))
  (setq result (tf-drawing-default-get))
  (tf-test-check "drawing default round-trip"
    (and result
         (= (nth 0 result) 6)
         (equal (tf-opt result "SHADOWX") 1.25 1e-9)))
  (tf-test-check "drawing default cleared"
    (and (tf-drawing-default-clear)
         (null (tf-drawing-default-get))))
  (if saved
    (tf-drawing-default-set saved)
    (tf-drawing-default-clear))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Shape profile checks (pure geometry)
;;; ---------------------------------------------------------------------------
(defun tf-test-profiles (/ rectangle rounded chamfer pill ellipse circle tag cloud callout
                           vertices min-y vertex target ellipse-profile circle-profile)
  (setq rectangle (tf-shape-local-profile 0 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        rounded (tf-shape-local-profile 1 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        chamfer (tf-shape-local-profile 2 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        pill (tf-shape-local-profile 3 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        ellipse (tf-shape-local-profile 4 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        circle (tf-shape-local-profile 5 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        tag (tf-shape-local-profile 6 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        cloud (tf-shape-local-profile 7 10.0 4.0 1.0 1.0 1.0 1.0 35.0)
        callout (tf-shape-local-profile 8 10.0 4.0 1.0 1.0 1.0 1.0 35.0))
  (tf-test-check "profile kinds map to native entities"
    (and (= (nth 0 rectangle) "POLYLINE")
         (= (nth 0 rounded) "POLYLINE")
         (= (nth 0 chamfer) "POLYLINE")
         (= (nth 0 pill) "POLYLINE")
         (= (nth 0 ellipse) "ELLIPSE")
         (= (nth 0 circle) "CIRCLE")
         (= (nth 0 tag) "POLYLINE")
         (= (nth 0 cloud) "POLYLINE")
         (= (nth 0 callout) "POLYLINE")))
  (tf-test-check "straight profiles have no bulges"
    (and (not (tf-test-profile-has-bulge-p (nth 2 rectangle)))
         (not (tf-test-profile-has-bulge-p (nth 2 chamfer)))
         (not (tf-test-profile-has-bulge-p (nth 2 tag)))
         (not (tf-test-profile-has-bulge-p (nth 2 callout)))))
  (tf-test-check "curved line profiles carry bulges"
    (and (tf-test-profile-has-bulge-p (nth 2 rounded))
         (tf-test-profile-has-bulge-p (nth 2 pill))
         (tf-test-profile-has-bulge-p (nth 2 cloud))))
  (tf-test-check "bulged profiles tessellate to dense points"
    (and (> (length (nth 1 cloud)) (length (nth 2 cloud)))
         (> (length (nth 1 rounded)) (length (nth 2 rounded)))))
  (setq vertices (nth 2 callout)
        min-y nil)
  (foreach vertex vertices
    (if (or (null min-y) (< (nth 1 vertex) min-y))
      (setq min-y (nth 1 vertex))))
  (tf-test-check "callout profile has seven vertices and a tail"
    (and (= (length vertices) 7)
         (< min-y -3.0)))
  (setq target (list "Profile" 10.0 4.0 2.5 0.0 0.0 0.0 0.0)
        ellipse-profile (tf-layout-profile target (tf-test-style 4) nil)
        circle-profile (tf-layout-profile target (tf-test-style 5) nil))
  (tf-test-check "ellipse layout profile has native geometry"
    (and (= (nth 0 ellipse-profile) "ELLIPSE")
         (nth 3 ellipse-profile)))
  (tf-test-check "circle layout profile has native geometry"
    (and (= (nth 0 circle-profile) "CIRCLE")
         (nth 4 circle-profile)))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Manual frame resizing (dynamic grips)
;;; ---------------------------------------------------------------------------
(defun tf-test-bounds-close-p (a b tolerance)
  (and a b
       (= (length a) 4)
       (= (length b) 4)
       (<= (abs (- (nth 0 a) (nth 0 b))) tolerance)
       (<= (abs (- (nth 1 a) (nth 1 b))) tolerance)
       (<= (abs (- (nth 2 a) (nth 2 b))) tolerance)
       (<= (abs (- (nth 3 a) (nth 3 b))) tolerance)
       t)
)

(defun tf-test-manual-resize (/ target style shape deltas base base-bounds resized resized-bounds
                                 expected tolerance text frame handle reactor data layer space
                                 target2 base2 base2-bounds stretched result decoded saved-busy
                                 active-bounds allow-entmake spec)
  (setq target (list "Manual" 12.0 4.5 2.5 0.45 5.0 7.0 0.0)
        tolerance 1e-5
        shape 0)
  (while (<= shape 8)
    (setq style (tf-style-normalize (tf-test-style shape)))
    (if (= shape 5)
      (setq deltas (list 0.5 0.5 0.5 0.5))
      (setq deltas (list 0.8 0.4 0.6 0.2)))
    (setq base (tf-layout-profile target style nil)
          base-bounds (tf-profile-local-bounds base target style)
          resized (tf-layout-profile-manual target style nil deltas)
          resized-bounds (tf-profile-local-bounds resized target style)
          expected (list (- (nth 0 base-bounds) (nth 0 deltas))
                         (+ (nth 1 base-bounds) (nth 1 deltas))
                         (- (nth 2 base-bounds) (nth 3 deltas))
                         (+ (nth 3 base-bounds) (nth 2 deltas))))
    (tf-test-check (strcat "manual resize rebuilds shape " (itoa shape))
      (tf-test-bounds-close-p resized-bounds expected tolerance))
    (if (or (= shape 1) (= shape 3))
      (tf-test-check (strcat "manual resize keeps rounded bulges " (itoa shape))
        (and (= (length (nth 2 resized)) 8)
             (tf-test-profile-has-bulge-p (nth 2 resized)))))
    (if (= shape 4)
      (tf-test-check "manual resize keeps native ellipse"
        (and (= (nth 0 resized) "ELLIPSE") (nth 3 resized))))
    (if (= shape 5)
      (tf-test-check "manual resize keeps true circle"
        (and (= (nth 0 resized) "CIRCLE")
             (nth 4 resized)
             (equal (- (nth 1 resized-bounds) (nth 0 resized-bounds))
                    (- (nth 3 resized-bounds) (nth 2 resized-bounds))
                    1e-6))))
    (setq shape (1+ shape)))
  ;; Cloud resizing solves exact scalloped bounds across normal aspect ratios.
  (foreach spec '((4.0 2.0 0.5) (4.0 2.0 1.0) (12.0 4.5 0.35) (2.5 14.0 0.8) (30.0 15.0 0.8) (30.0 4.0 1.0))
    (setq resized (tf-shape-resized-profile 7 0.35 0.35 0.35 0.35
                                            (nth 2 spec) (nth 0 spec) (nth 1 spec))
          resized-bounds (tf-profile-geometry-bounds resized)
          expected (list (* -0.5 (nth 0 spec)) (* 0.5 (nth 0 spec))
                         (* -0.5 (nth 1 spec)) (* 0.5 (nth 1 spec))))
    (tf-test-check (strcat "manual resize cloud bounds "
                           (rtos (nth 0 spec) 2 2) "x" (rtos (nth 1 spec) 2 2))
      (tf-test-bounds-close-p resized-bounds expected tolerance)))
  (setq decoded
    (tf-manual-decode
      (list (cons "MANUAL" (tf-manual-encode (list 1.0 -0.5 0.25 2.0))))))
  (tf-test-check "manual override encode/decode round-trip"
    (and decoded
         (equal (nth 0 decoded) 1.0 1e-9)
         (equal (nth 1 decoded) -0.5 1e-9)
         (equal (nth 2 decoded) 0.25 1e-9)
         (equal (nth 3 decoded) 2.0 1e-9)))
  (tf-test-check "manual override clears when all deltas are zero"
    (null (tf-manual-encode (list 0.0 0.0 0.0 0.0))))
  (setq text (tf-test-create-text-at "Encase manual frame" 2.5 45.0 15.0))
  (tf-test-check "create manual-resize TEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq style (tf-style-normalize (tf-test-style 3)))
      (setq result (tf-apply-frame text style)
            frame (tf-test-frame-of text))
      (tf-test-check "manual-resize base frame applied"
        (and result frame (not (tf-erased-p frame))))
      (if frame
        (progn
          (setq reactor (tf-reactored-p frame))
          (tf-test-check "primary frame has frame reactor"
            (and reactor
                 (tf-frame-marker-p (vlr-data reactor))
                 (equal (tf-reactor-handle reactor)
                        (cdr (assoc 5 (entget text))))))
          (setq handle (cdr (assoc 5 (entget text)))
                deltas (list 1.25 0.75 0.5 0.25))
          (setq saved-busy *tf-busy* *tf-busy* t)
          (tf-write-aux text
            (tf-aux-set (tf-read-aux text) "MANUAL" (tf-manual-encode deltas)))
          (setq *tf-busy* saved-busy)
          (tf-refresh-text text)
          (setq frame (tf-test-frame-of text)
                target (tf-target-for-frame text (entget text))
                base (tf-layout-profile target style nil)
                base-bounds (tf-profile-local-bounds base target style)
                resized-bounds (tf-frame-local-bounds frame target style)
                expected (list (- (nth 0 base-bounds) (nth 0 deltas))
                               (+ (nth 1 base-bounds) (nth 1 deltas))
                               (- (nth 2 base-bounds) (nth 3 deltas))
                               (+ (nth 3 base-bounds) (nth 2 deltas))))
          (tf-test-check "manual size applies to primary frame"
            (tf-test-bounds-close-p resized-bounds expected tolerance))
          (tf-test-check "manual size keeps pill bulges on the frame"
            (and (= (cdr (assoc 0 (entget frame))) "LWPOLYLINE")
                 (tf-test-has-bulge-p (entget frame))))
          (setq data (entget text))
          (setq data
            (subst (cons 1 "Encase manual frame stretched text")
                   (assoc 1 data) data))
          (setq saved-busy *tf-busy* *tf-busy* t)
          (entmod data)
          (tf-test-touch text)
          (setq *tf-busy* saved-busy)
          (tf-refresh-text text)
          (setq frame (tf-test-frame-of text)
                target2 (tf-target-for-frame text (entget text))
                base2 (tf-layout-profile target2 style nil)
                base2-bounds (tf-profile-local-bounds base2 target2 style)
                resized-bounds (tf-frame-local-bounds frame target2 style)
                expected (list (- (nth 0 base2-bounds) (nth 0 deltas))
                               (+ (nth 1 base2-bounds) (nth 1 deltas))
                               (- (nth 2 base2-bounds) (nth 3 deltas))
                               (+ (nth 3 base2-bounds) (nth 2 deltas))))
          (tf-test-check "manual size survives text fit refresh"
            (and (tf-test-bounds-close-p resized-bounds expected tolerance)
                 (equal (tf-manual-decode (tf-read-aux text)) deltas 1e-5)))
          (setq result (tf-apply-targets (list text) style nil))
          (setq frame (tf-test-frame-of text)
                active-bounds (tf-frame-local-bounds frame target2 style))
          (tf-test-check "explicit style re-application resets manual size"
            (and result
                 (= (car result) 1)
                 (null (tf-manual-decode (tf-read-aux text)))
                 (tf-test-bounds-close-p active-bounds base2-bounds tolerance)))
          ;; Simulate a stretched pill frame and let the resize handler derive
          ;; and store the manual override from the edited frame geometry.
          (setq stretched (tf-layout-profile-manual target2 style nil deltas)
                space (tf-space-object text)
                layer (tf-resolve-layer (entget text) style)
                allow-entmake
                  (equal (strcase (if (cdr (assoc 410 (entget text)))
                                    (cdr (assoc 410 (entget text)))
                                    "Model"))
                         (strcase (tf-active-space))))
          (setq saved-busy *tf-busy* *tf-busy* t)
          (setq frame
            (tf-write-frame frame stretched layer style (nth 7 target2)
                            (strcat "F1|" handle) space allow-entmake))
          (if frame
            (progn
              (tf-apply-manual-frame frame handle)
              (setq frame (tf-test-frame-of text)
                    resized-bounds (tf-frame-local-bounds frame target2 style)
                    expected (list (- (nth 0 base2-bounds) (nth 0 deltas))
                                   (+ (nth 1 base2-bounds) (nth 1 deltas))
                                   (- (nth 2 base2-bounds) (nth 3 deltas))
                                   (+ (nth 3 base2-bounds) (nth 2 deltas))))))
          (setq *tf-busy* saved-busy)
          (tf-test-check "edited frame geometry stores manual deltas"
            (and frame
                 (equal (tf-manual-decode (tf-read-aux text)) deltas 1e-5)
                 (tf-test-bounds-close-p resized-bounds expected tolerance)))))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Smart auto-frame rules
;;; ---------------------------------------------------------------------------
(defun tf-test-rules (/ text old-rules old-style decoded preset-style entity-rule mismatch-rule)
  (setq decoded (tf-autorule-decode (tf-autorule-encode '("EL-*" "Standard" "Room Tag"))))
  (tf-test-check "auto-rule encode/decode round-trip"
    (and decoded
         (equal (nth 0 decoded) "EL-*")
         (equal (nth 1 decoded) "Standard")
         (equal (nth 2 decoded) "Room Tag")))
  (tf-test-check "auto-rule wildcard matching"
    (and (tf-wildcard-match-p "EL-*" "EL-WALL")
         (tf-wildcard-match-p "el-*" "EL-WALL")
         (not (tf-wildcard-match-p "EL-*" "A-WALL"))))
  (setq text (tf-test-create-text "Encase rule test" 2.5))
  (tf-test-check "create rule-test TEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (setq old-rules *tf-auto-rules*
            old-style *tf-style*)
      (tf-load-presets)
      (tf-preset-add "SELFTEST_RULE" (tf-test-style 5))
      (setq entity-rule (list "0" "standard" "SELFTEST_RULE")
            mismatch-rule (list "OTHER" "*" "SELFTEST_RULE"))
      (tf-test-check "auto-rule matches layer and text style"
        (and (tf-rule-matches-p entity-rule text)
             (not (tf-rule-matches-p mismatch-rule text))))
      (setq *tf-auto-rules* (list entity-rule))
      (setq preset-style (tf-rule-style-for-entity text))
      (tf-test-check "auto-rule selects preset style"
        (and preset-style (= (nth 0 preset-style) 5)))
      (setq *tf-auto-rules* (list (list "0" "Standard" "")))
      (tf-test-check "auto-rule without preset falls back to current style"
        (equal (nth 0 (tf-rule-style-for-entity text)) (nth 0 *tf-style*)))
      (setq *tf-auto-rules* old-rules
            *tf-style* old-style)
      (tf-preset-delete "SELFTEST_RULE")
      (entdel text)))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Plugin update helpers
;;; ---------------------------------------------------------------------------
(defun tf-test-update-pure (/ content manifest old-feed)
  (setq content
    (strcat "(setq *tf-build* \"9999.1.1\")\n"
            "(defun c:TEXTFRAME () (princ))\n"))
  (tf-test-check "version validation"
    (and (tf-version-valid-p "2026.12.17.1")
         (not (tf-version-valid-p "abc"))
         (not (tf-version-valid-p "1..2"))
         (not (tf-version-valid-p ".1"))
         (not (tf-version-valid-p "1."))))
  (tf-test-check "version comparison"
    (and (> (tf-version-compare "2026.12.18.1" "2026.12.17.1") 0)
         (= (tf-version-compare "2026.12.17.1" "2026.12.17.1") 0)
         (< (tf-version-compare "2026.12.17.1" "2026.12.18.1") 0)
         (= (tf-version-compare "2026.12.16" "2026.12.16.0") 0)))
  (tf-test-check "version parsed from LISP source"
    (equal (tf-update-version-from-content content) "9999.1.1"))
  (setq manifest
    (strcat "Version=9999.2.0\n"
            "URL=https://example.invalid/TextFramer.lsp\n"))
  (tf-test-check "manifest version and URL parsed"
    (and (equal (tf-update-version-from-content manifest) "9999.2.0")
         (equal (tf-manifest-get manifest "URL")
                "https://example.invalid/TextFramer.lsp")))
  (tf-test-check "LISP update content check"
    (and (tf-update-lisp-p content)
         (not (tf-update-lisp-p manifest))
         (not (tf-update-lisp-p "not a source file"))))
  (tf-test-check "LISP balance check"
    (and (tf-lisp-balanced-p content)
         (tf-lisp-balanced-p "(defun x () (princ \"(\"))")
         (tf-lisp-balanced-p "(defun x () ; )\n (princ))")
         (not (tf-lisp-balanced-p "(defun x ()"))))
  (setq old-feed *tf-update-feed*)
  (setq *tf-update-feed* *tf-update-default-feed*)
  (tf-test-check "built-in update channel resolves"
    (and (tf-text-p *tf-update-default-feed*)
         (tf-text-p *tf-update-channel-name*)
         (equal (tf-update-feed-effective) *tf-update-default-feed*)
         (equal (tf-update-feed-display) *tf-update-channel-name*)
         (null (tf-update-feed-disabled-p))))
  (setq *tf-update-feed* "NONE")
  (tf-test-check "disabled update source resolves"
    (and (tf-update-feed-disabled-p)
         (equal (tf-update-feed-effective) "")
         (equal (tf-update-feed-display) "(disabled)")))
  (setq *tf-update-feed* "C:/temp/custom-feed.txt")
  (tf-test-check "custom update source resolves"
    (and (equal (tf-update-feed-effective) "C:/temp/custom-feed.txt")
         (equal (tf-update-feed-display) "C:/temp/custom-feed.txt")))
  (setq *tf-update-feed* "")
  (tf-test-check "blank update source uses built-in channel"
    (equal (tf-update-feed-effective) *tf-update-default-feed*))
  (setq *tf-update-feed* old-feed)
  (princ)
)

(defun tf-test-update-apply (/ dir feed target backup content lines file written
                              backup-text old-feed old-target old-auto old-staged
                              old-message result item)
  (setq old-feed *tf-update-feed*
        old-target *tf-update-target*
        old-auto *tf-update-auto*
        old-staged *tf-update-staged*
        old-message *tf-update-message*
        dir (tf-dcl-dir))
  (if (not (vl-file-directory-p dir))
    (vl-catch-all-apply 'vl-mkdir (list dir)))
  (setq feed (strcat dir "\\selftest-feed.lsp")
        target (strcat dir "\\selftest-target.lsp")
        backup (strcat target ".bak"))
  (foreach item (list feed target backup (strcat target ".new"))
    (if (findfile item)
      (vl-catch-all-apply 'vl-file-delete (list item))))
  (setq lines
    (list ";;; selftest feed"
          "(setq *tf-build* \"9999.1.1\")"
          "(defun c:TEXTFRAME () (princ))"))
  (setq file (open feed "w"))
  (if file
    (progn
      (foreach line lines (write-line line file))
      (close file)))
  (setq file (open target "w"))
  (if file
    (progn
      (write-line "old target" file)
      (close file)))
  (setq *tf-update-feed* feed
        *tf-update-target* target
        *tf-update-auto* nil
        *tf-update-staged* nil
        *tf-update-message* nil)
  (setq result (vl-catch-all-apply 'tf-update-check '()))
  (tf-test-check "update check stages a newer build"
    (and result
         (not (vl-catch-all-error-p result))
         *tf-update-staged*
         (equal (car *tf-update-staged*) "9999.1.1")
         (tf-text-p *tf-update-message*)))
  (setq result (vl-catch-all-apply 'tf-update-apply '()))
  (setq written (tf-read-text-file target)
        backup-text (tf-read-text-file backup))
  (tf-test-check "update apply writes the new file and keeps a backup"
    (and result
         (not (vl-catch-all-error-p result))
         written
         (vl-string-search "9999.1.1" written)
         backup-text
         (equal backup-text "old target")
         (null *tf-update-staged*)
         (null (findfile (strcat target ".new")))))
  (foreach item (list feed target backup (strcat target ".new"))
    (if (findfile item)
      (vl-catch-all-apply 'vl-file-delete (list item))))
  (setq *tf-update-feed* old-feed
        *tf-update-target* old-target
        *tf-update-auto* old-auto
        *tf-update-staged* old-staged
        *tf-update-message* old-message)
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Quick preset apply
;;; ---------------------------------------------------------------------------
(defun tf-test-preset-apply (/ text old-style result frame settings-path saved-settings
                              had-settings)
  (setq old-style *tf-style*
        settings-path (tf-settings-path)
        saved-settings (tf-read-text-file settings-path)
        had-settings (if (tf-text-p saved-settings) t nil))
  (setq text (tf-test-create-text "Encase preset apply" 2.5))
  (tf-test-check "create preset-apply TEXT" (and text (not (tf-erased-p text))))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (tf-load-presets)
      (tf-preset-add "SELFTEST_APPLY" (tf-test-style 5))
      (setq result
        (vl-catch-all-apply 'tf-apply-preset
          (list "SELFTEST_APPLY" (list text))))
      (tf-test-check "preset apply accepts explicit targets"
        (and result (not (vl-catch-all-error-p result))))
      (setq frame (tf-test-frame-of text))
      (tf-test-check "preset apply uses the preset style"
        (and frame
             (= (tf-test-link-shape text) 5)
             (tf-test-valid-frame-p frame text)))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))
      (tf-preset-delete "SELFTEST_APPLY")
      (setq *tf-style* old-style)
      ;; tf-apply-preset saves the preset as the session style. Put the
      ;; user's settings file back exactly as it was.
      (if had-settings
        (tf-update-write-lines settings-path saved-settings)
        (if (findfile settings-path)
          (vl-catch-all-apply 'vl-file-delete (list settings-path))))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Frame any object
;;; ---------------------------------------------------------------------------
(defun tf-test-object (/ line style result frame bbox line-bbox target profile)
  (setq line (tf-test-create-line))
  (tf-test-check "create LINE" (and line (not (tf-erased-p line))))
  (if line
    (progn
      (setq *tf-test-extras* (cons line *tf-test-extras*))
      (setq style (tf-test-style 0))
      (setq target (tf-read-target line (entget line)))
      (tf-test-check "line has a measurable target" target)
      (setq profile (tf-layout-profile target style nil))
      (tf-test-check "flat line gets a visible profile"
        (tf-profile-valid-p profile))
      (tf-test-check "frameable object accepts a line"
        (tf-frameable-object-p line))
      (setq result
        (vl-catch-all-apply 'tf-apply-targets
          (list (list line line) style nil)))
      (tf-test-check "object apply deduplicates repeated targets"
        (and result
             (not (vl-catch-all-error-p result))
             (= (car result) 1)
             (= (cadr result) 0)))
      (setq frame (tf-test-frame-of line))
      (tf-test-check "line frame is valid and owned by the line"
        (tf-test-valid-frame-p frame line))
      (if frame
        (progn
          (setq *tf-test-frames* (cons frame *tf-test-frames*))
          (setq bbox (tf-test-bbox frame)
                line-bbox (tf-test-bbox line))
          (tf-test-check "line frame contains the line extents"
            (tf-test-contains-p bbox line-bbox 1e-4))
          (tf-test-check "frame entities are not frameable objects"
            (not (tf-frameable-object-p frame)))
          (setq result (tf-remove-text-frame line))
          (tf-test-check "remove frame from arbitrary line" (eq result t))
          (tf-test-check "line link cleared" (null (tf-read-style line)))
          (tf-test-check "line frame erased" (tf-erased-p frame))))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Group frames
;;; ---------------------------------------------------------------------------
(defun tf-test-group (/ primary secondary style result frame primary-handle
                        secondary-handle frame-bbox primary-bbox secondary-bbox)
  (setq primary (tf-test-create-text "Encase group one" 2.5)
        secondary (tf-test-create-text-at "Encase group two" 2.5 30.0 0.0))
  (tf-test-check "create group texts"
    (and primary secondary (not (tf-erased-p primary)) (not (tf-erased-p secondary))))
  (if (and primary secondary)
    (progn
      (setq *tf-test-texts* (cons primary *tf-test-texts*))
      (setq *tf-test-texts* (cons secondary *tf-test-texts*))
      (setq style (tf-test-style 0))
      (setq primary-handle (cdr (assoc 5 (entget primary)))
            secondary-handle (cdr (assoc 5 (entget secondary))))
      (tf-write-aux primary
        (tf-aux-set (tf-read-aux primary) "GROUP" secondary-handle))
      (tf-set-xdata secondary *tf-group-app* (strcat "G1|" primary-handle))
      (setq result
        (vl-catch-all-apply 'tf-apply-frame (list primary style)))
      (tf-test-check "group frame applied"
        (and result (not (vl-catch-all-error-p result))))
      (setq frame (tf-test-frame-of primary))
      (tf-test-check "group frame is valid" (tf-test-valid-frame-p frame primary))
      (tf-test-check "group primary and member links"
        (and (tf-group-primary-p primary)
             (eq (tf-group-primary secondary) primary)
             (eq (tf-group-effective-entity secondary) primary)
             (null (tf-test-frame-of secondary))))
      (if frame
        (progn
          (setq *tf-test-frames* (cons frame *tf-test-frames*))
          (setq frame-bbox (tf-test-bbox frame)
                primary-bbox (tf-test-bbox primary)
                secondary-bbox (tf-test-bbox secondary))
          (tf-test-check "group frame covers every member"
            (and (tf-test-contains-p frame-bbox primary-bbox 1e-3)
                 (tf-test-contains-p frame-bbox secondary-bbox 1e-3)))))
      (setq result
        (vl-catch-all-apply 'tf-refresh-text (list secondary)))
      (tf-test-check "refreshing a member refreshes the shared frame"
        (and result
             (not (vl-catch-all-error-p result))
             (tf-test-valid-frame-p (tf-test-frame-of primary) primary)))
      (setq result
        (vl-catch-all-apply 'tf-apply-frame
          (list secondary (tf-test-style 5))))
      (tf-test-check "styling a member updates the shared frame"
        (and result
             (not (vl-catch-all-error-p result))
             (= (tf-test-link-shape primary) 5)
             (null (tf-test-link-shape secondary))))
      (setq frame (tf-test-frame-of primary))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))
      (tf-test-check "member restyle keeps the native entity"
        (and frame (= (cdr (assoc 0 (entget frame))) "CIRCLE")))
      (setq result (tf-remove-text-frame secondary))
      (tf-test-check "removing a member leaves the group"
        (and result
             (null (tf-group-primary-handle secondary))
             (null (tf-group-handles primary))
             (null (tf-test-frame-of secondary))))
      (setq frame (tf-test-frame-of primary))
      (if frame (setq *tf-test-frames* (cons frame *tf-test-frames*)))
      (setq result (tf-remove-text-frame primary))
      (tf-test-check "remove group primary frame"
        (and result
             (null (tf-test-frame-of primary))
             (and frame (tf-erased-p frame))))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Copied-frame repair
;;; ---------------------------------------------------------------------------
(defun tf-test-copied-repair (/ original copy style result original-frame copy-frame
                                original-handle copy-handle bbox vertices owner
                                copy-link copy-frame-handle)
  (setq original (tf-test-create-text "Encase copy original" 2.5)
        copy (tf-test-create-text-at "Encase copy copy" 2.5 0.0 30.0))
  (tf-test-check "create copied-frame texts"
    (and original copy (not (tf-erased-p original)) (not (tf-erased-p copy))))
  (if (and original copy)
    (progn
      (setq *tf-test-texts* (cons original *tf-test-texts*))
      (setq *tf-test-texts* (cons copy *tf-test-texts*))
      (setq style (tf-test-style 0))
      (setq result
        (vl-catch-all-apply 'tf-apply-frame (list original style)))
      (tf-test-check "apply original frame"
        (and result (not (vl-catch-all-error-p result))))
      (setq original-frame (tf-test-frame-of original)
            original-handle (cdr (assoc 5 (entget original))))
      (if original-frame
        (setq *tf-test-frames* (cons original-frame *tf-test-frames*)))
      (tf-set-xdata copy *tf-text-app*
        (tf-read-xdata-string original *tf-text-app*))
      (setq bbox (tf-test-bbox copy))
      (if bbox
        (setq vertices
          (list
            (list (- (car (car bbox)) 1.0) (- (cadr (car bbox)) 1.0) 0.0)
            (list (+ (car (cadr bbox)) 1.0) (- (cadr (car bbox)) 1.0) 0.0)
            (list (+ (car (cadr bbox)) 1.0) (+ (cadr (cadr bbox)) 1.0) 0.0)
            (list (- (car (car bbox)) 1.0) (+ (cadr (cadr bbox)) 1.0) 0.0)))
        (setq vertices nil))
      (setq owner (strcat "F1|" original-handle))
      (setq copy-frame
        (if vertices
          (tf-create-polyline-frame vertices "0" style 0.0 owner nil t)
          nil))
      (tf-test-check "create copied orphan frame"
        (and copy-frame
             (not (tf-erased-p copy-frame))
             (tf-owned-entity-by copy-frame owner)))
      (if copy-frame
        (setq *tf-test-frames* (cons copy-frame *tf-test-frames*)))
      (setq *tf-busy* t)
      (setq result (tf-clean-space (tf-active-space)))
      (setq *tf-busy* nil)
      (tf-test-check "clean repairs a copied frame"
        (and result (>= (cadr result) 1)))
      (setq copy-frame-handle
        (if (and copy-frame (not (tf-erased-p copy-frame)))
          (cdr (assoc 5 (entget copy-frame)))
          nil))
      (setq copy-link
        (tf-link-parse (tf-read-xdata-string copy *tf-text-app*)))
      (setq copy-handle (cdr (assoc 5 (entget copy))))
      (tf-test-check "copied link now points at its own frame"
        (and copy-link
             copy-frame-handle
             (equal (strcase (car copy-link))
                    (strcase copy-frame-handle))))
      (tf-test-check "copied frame owner now points at the copy"
        (and copy-frame
             (tf-owned-frame copy-frame copy-handle)))
      (tf-test-check "original and copied frames are valid"
        (and (tf-test-valid-frame-p (tf-test-frame-of original) original)
             (tf-test-valid-frame-p (tf-test-frame-of copy) copy)))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Diagnostics
;;; ---------------------------------------------------------------------------
(defun tf-test-diagnostics (/ result text reactor-count)
  (setq result (tf-space-diagnostics (tf-active-space)))
  (tf-test-check "diagnostics return linked/orphan/missing counts"
    (and result
         (listp result)
         (= (length result) 3)
         (numberp (car result))
         (numberp (cadr result))
         (numberp (caddr result))
         (>= (car result) 0)
         (>= (cadr result) 0)
         (>= (caddr result) 0)))
  (setq reactor-count (tf-count-marked-reactors :vlr-object-reactor))
  (tf-test-check "marked reactor count"
    (and (numberp reactor-count) (>= reactor-count 0)))
  (setq text (tf-test-create-text "Encase diagnostics" 2.5))
  (if text
    (progn
      (setq *tf-test-texts* (cons text *tf-test-texts*))
      (tf-apply-frame text (tf-test-style 0))
      (setq result (tf-space-diagnostics (tf-active-space)))
      (tf-test-check "diagnostics count a linked object"
        (and result (>= (car result) 1)))))
  (princ)
)

(defun tf-test-commands (/ names name)
  (setq names
    '(C:TEXTFRAME C:ENCASE C:TEXTFRAMEALL C:TEXTFRAMEFAST
      C:TEXTFRAMEOBJECT C:TEXTFRAMEGROUP C:TEXTFRAMEUNGROUP
      C:TEXTFRAMEREMOVE C:TEXTFRAMEREMOVEALL C:TEXTFRAMERELOAD
      C:TEXTFRAMERELOADALL C:TEXTFRAMECLEAN C:TEXTFRAMERESTYLE
      C:TEXTFRAMEMATCH C:TEXTFRAMEHIDE C:TEXTFRAMESHOW C:TEXTFRAMETOGGLE
      C:TEXTFRAMEAUTO C:TEXTFRAMEAUTORULE C:TEXTFRAMERULES
      C:TEXTFRAMEANNO C:TEXTFRAMEEXTENDED
      C:TEXTFRAMEPRESET C:TEXTFRAMEPRESETAPPLY C:TEXTFRAMEDEFAULT
      C:TEXTFRAMEMANAGER C:TEXTFRAMEBATCH C:TEXTFRAMEDIAG
      C:TEXTFRAMEUPDATE C:TEXTFRAMESTATUS C:TEXTFRAMEHELP
      C:TEXTFRAMERUNLOAD C:TEXTFRAMERTEST))
  (foreach name names
    (tf-test-check
      (strcat "command defined: " (vl-princ-to-string name))
      (member name (atoms-family 0))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Cleanup
;;; ---------------------------------------------------------------------------
(defun tf-test-cleanup (/ frame text link handle aux block)
  (setq *tf-busy* t)
  ;; Frames tracked directly; tf-erase-frame skips already-erased ones.
  (foreach frame *tf-test-frames*
    (if (and frame (not (tf-erased-p frame)))
      (tf-erase-frame frame)))
  ;; Per-text cleanup also removes outer, shadow, and fill entities.
  (foreach text *tf-test-texts*
    (if (and text (not (tf-erased-p text)))
      (progn
        (setq handle (cdr (assoc 5 (entget text))))
        (setq link (tf-link-parse (tf-read-xdata-string text *tf-text-app*)))
        (if link
          (progn
            (setq frame (handent (car link)))
            (if (and frame (not (tf-erased-p frame)))
              (tf-erase-frame frame))
            (setq aux (tf-read-aux text))
            (tf-erase-aux text aux)))
        (tf-cache-remove handle)
        (entdel text))))
  (foreach text *tf-test-extras*
    (if (and text (not (tf-erased-p text)))
      (entdel text)))
  (setq block (tblobjname "BLOCK" "TF_SELFTEST_BLOCK"))
  (if block
    (vl-catch-all-apply 'entdel (list block)))
  (setq *tf-test-frames* nil
        *tf-test-texts* nil
        *tf-test-extras* nil
        *tf-pending* nil
        *tf-pending-erase* nil
        *tf-pending-group* nil
        *tf-pending-frame* nil
        *tf-command-active* nil
        *tf-anno-pending* nil
        *tf-auto-armed* nil
        *tf-auto-before* nil
        *tf-auto-space* nil
        *tf-busy* nil)
  (princ)
)

(defun tf-test-run (test / result)
  (setq result (vl-catch-all-apply test '()))
  (if (vl-catch-all-error-p result)
    (progn
      (setq *tf-test-fail* (1+ *tf-test-fail*))
      (princ (strcat "\n  ERROR in " (vl-princ-to-string test) ": "
                     (vl-catch-all-error-message result)))))
  result
)

;;; ---------------------------------------------------------------------------
;;; Command
;;; ---------------------------------------------------------------------------
(defun c:TEXTFRAMERTEST (/ result ready saved-auto loaded)
  (setq loaded (member 'TF-DXF-LINEWEIGHT (atoms-family 0)))
  (if (not loaded)
    (princ "\nEncase is not loaded in this drawing. Load lisp\\TextFramer.lsp first.")
    (progn
      (setq ready
        (and (boundp '*tf-build*)
             (equal *tf-build* *tf-test-build*)
             (member 'TF-UNIT-MM-PER (atoms-family 0))
             (member 'TF-ELLIPSE-GEOMETRY (atoms-family 0))))
      (if (not ready)
        (princ (strcat "\nEncase self-test: the loaded TextFramer.lsp is not the current build."
                       "\n  Loaded build: "
                       (if (boundp '*tf-build*) *tf-build* "older/unknown")
                       "\n  Test build:   " *tf-test-build*
                       "\nRun TEXTFRAMERUNLOAD, then load lisp\\TextFramer.lsp again."))
        (progn
          (princ "\nEncase self-test. Use a scratch drawing only.")
          (princ "\nRunning")
          (setq saved-auto *tf-auto-frame*
                *tf-auto-frame* nil)
          (setq *tf-test-pass* 0
                *tf-test-fail* 0
                *tf-test-frames* nil
                *tf-test-texts* nil
                *tf-test-extras* nil)
          (tf-test-run 'tf-test-pure)
          (tf-test-run 'tf-test-options)
          (tf-test-run 'tf-test-profiles)
          (tf-test-run 'tf-test-manual-resize)
          (tf-test-run 'tf-test-commands)
          (tf-test-run 'tf-test-shapes)
          (tf-test-run 'tf-test-refresh)
          (tf-test-run 'tf-test-mtext)
          (tf-test-run 'tf-test-aux)
          (tf-test-run 'tf-test-auto)
          (tf-test-run 'tf-test-clean)
          (tf-test-run 'tf-test-attrib)
          (tf-test-run 'tf-test-erase)
          (tf-test-run 'tf-test-presets)
          (tf-test-run 'tf-test-default)
          (tf-test-run 'tf-test-rules)
          (tf-test-run 'tf-test-update-pure)
          (tf-test-run 'tf-test-preset-apply)
          (tf-test-run 'tf-test-object)
          (tf-test-run 'tf-test-group)
          (tf-test-run 'tf-test-copied-repair)
          (tf-test-run 'tf-test-diagnostics)
          (tf-test-run 'tf-test-update-apply)
          (tf-test-run 'tf-test-cleanup)
          (setq *tf-auto-frame* saved-auto)
          (princ (strcat "\n\nEncase self-test: "
                         (itoa *tf-test-pass*) " passed, "
                         (itoa *tf-test-fail*) " failed."))
          (if (= *tf-test-fail* 0)
            (princ "\nTEXT FRAMER SELFTEST OK.")
            (princ "\nTEXT FRAMER SELFTEST FAILED."))))))
  (princ)
)

(if (member 'TF-DXF-LINEWEIGHT (atoms-family 0))
  (princ "\nEncase self-test loaded. Run TEXTFRAMERTEST in a scratch drawing.")
  (princ "\nEncase self-test loaded, but TextFramer.lsp is not loaded in this drawing. Load lisp\\TextFramer.lsp first."))
(princ)
