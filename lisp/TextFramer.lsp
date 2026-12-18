;;; ===========================================================================
;;; TextFramer.lsp
;;; Automatic text frames for AutoCAD and ZWCAD.
;;;
;;; Commands:
;;;   ENCASE           Branded alias for TEXTFRAME.
;;;   TEXTFRAME        Frame selected TEXT/MTEXT objects (DCL dialog).
;;;   TEXTFRAMEREMOVE  Remove frames from selected TEXT/MTEXT objects.
;;;   TEXTFRAMERELOAD  Reattach reactors and refresh links in this space.
;;;   TEXTFRAMERUNLOAD Remove the LISP reactors (frames stay in the drawing).
;;;
;;; The DCL dialog source is embedded below between the DCL-BEGIN and DCL-END
;;; markers. At run time it is written to %TEMP%\TextFramer\TextFramer.dcl.
;;; Run scripts\build-lisp.ps1 to regenerate the standalone TextFramer.dcl.
;;;
;;; Load only one Encase implementation at a time (this LISP version or
;;; the .NET plugin): both use the same XData application names.
;;; ===========================================================================
;;; DCL-BEGIN
(setq *tf-dcl-lines*
  (list
    "textframer : dialog {"
    "  label = \"Encase - Text Frames\";"
    "  : row {"
    "    : column {"
    "      : boxed_column {"
    "        label = \"Preset\";"
    "        : popup_list {"
    "          key = \"preset\";"
    "          width = 28;"
    "        }"
    "        : row {"
    "          : button {"
    "            key = \"presetsave\";"
    "            label = \"Save preset...\";"
    "          }"
    "          : button {"
    "            key = \"default\";"
    "            label = \"Drawing default\";"
    "          }"
    "        }"
    "      }"
    "      : boxed_column {"
    "        label = \"Frame shape\";"
    "        : list_box {"
    "          key = \"shape\";"
    "          height = 6;"
    "          width = 28;"
    "        }"
    "      }"
    "      : boxed_column {"
    "        label = \"Sizing\";"
    "        : edit_box {"
    "          key = \"padding\";"
    "          label = \"Padding:\";"
    "          edit_width = 8;"
    "        }"
    "        : toggle {"
    "          key = \"padmode\";"
    "          label = \"Absolute (drawing units)\";"
    "        }"
    "        : row {"
    "          : edit_box {"
    "            key = \"padl\";"
    "            label = \"L\";"
    "            edit_width = 6;"
    "          }"
    "          : edit_box {"
    "            key = \"padr\";"
    "            label = \"R\";"
    "            edit_width = 6;"
    "          }"
    "        }"
    "        : row {"
    "          : edit_box {"
    "            key = \"padt\";"
    "            label = \"T\";"
    "            edit_width = 6;"
    "          }"
    "          : edit_box {"
    "            key = \"padb\";"
    "            label = \"B\";"
    "            edit_width = 6;"
    "          }"
    "        }"
    "        : edit_box {"
    "          key = \"amount\";"
    "          label = \"Corner/bump (%):\";"
    "          edit_width = 8;"
    "        }"
    "        : toggle {"
    "          key = \"matchrot\";"
    "          label = \"Match text rotation\";"
    "        }"
    "      }"
    "    }"
    "    : column {"
    "      : boxed_column {"
    "        label = \"Preview\";"
    "        : image {"
    "          key = \"preview\";"
    "          width = 56;"
    "          height = 15;"
    "          color = 0;"
    "        }"
    "        : text {"
    "          key = \"sample\";"
    "          label = \"Selected text\";"
    "        }"
    "      }"
    "      : boxed_column {"
    "        label = \"Appearance\";"
    "        : popup_list {"
    "          key = \"color\";"
    "          label = \"Color:\";"
    "          width = 22;"
    "        }"
    "        : popup_list {"
    "          key = \"lw\";"
    "          label = \"Line weight:\";"
    "          width = 22;"
    "        }"
    "        : edit_box {"
    "          key = \"lt\";"
    "          label = \"Linetype:\";"
    "          edit_width = 20;"
    "        }"
    "        : edit_box {"
    "          key = \"lts\";"
    "          label = \"LT scale:\";"
    "          edit_width = 8;"
    "        }"
    "        : edit_box {"
    "          key = \"tc\";"
    "          label = \"True color (-1 off):\";"
    "          edit_width = 10;"
    "        }"
    "        : edit_box {"
    "          key = \"trans\";"
    "          label = \"Transparency (-1 off):\";"
    "          edit_width = 8;"
    "        }"
    "      }"
    "    }"
    "  }"
    "  : row {"
    "    : boxed_column {"
    "      label = \"Double frame and shadow\";"
    "      : edit_box {"
    "        key = \"double\";"
    "        label = \"Outer gap:\";"
    "        edit_width = 8;"
    "      }"
    "      : row {"
    "        : edit_box {"
    "          key = \"shadowx\";"
    "          label = \"Shadow X:\";"
    "          edit_width = 8;"
    "        }"
    "        : edit_box {"
    "          key = \"shadowy\";"
    "          label = \"Shadow Y:\";"
    "          edit_width = 8;"
    "        }"
    "      }"
    "      : popup_list {"
    "        key = \"bg\";"
    "        label = \"Background:\";"
    "        width = 20;"
    "      }"
    "      : popup_list {"
    "        key = \"bgc\";"
    "        label = \"Fill color:\";"
    "        width = 20;"
    "      }"
    "      : edit_box {"
    "        key = \"bgpat\";"
    "        label = \"Pattern name:\";"
    "        edit_width = 10;"
    "      }"
    "      : edit_box {"
    "        key = \"bgscale\";"
    "        label = \"Pattern scale:\";"
    "        edit_width = 8;"
    "      }"
    "      : edit_box {"
    "        key = \"bgangle\";"
    "        label = \"Pattern angle:\";"
    "        edit_width = 8;"
    "      }"
    "      : edit_box {"
    "        key = \"gradname\";"
    "        label = \"Gradient name:\";"
    "        edit_width = 10;"
    "      }"
    "    }"
    "    : boxed_column {"
    "      label = \"Layer and behaviour\";"
    "      : toggle {"
    "        key = \"uselayer\";"
    "        label = \"Use text layer\";"
    "      }"
    "      : edit_box {"
    "        key = \"layer\";"
    "        label = \"Frame layer:\";"
    "        edit_width = 20;"
    "      }"
    "      : toggle {"
    "        key = \"lock\";"
    "        label = \"Frames on locked layer\";"
    "      }"
    "      : toggle {"
    "        key = \"autoframe\";"
    "        label = \"Auto-frame new text\";"
    "      }"
    "      : toggle {"
    "        key = \"annorefresh\";"
    "        label = \"Refresh on annotation scale\";"
    "      }"
    "      : toggle {"
    "        key = \"extended\";"
    "        label = \"Tables, leaders, blocks\";"
    "      }"
    "    }"
    "  }"
    "  : text {"
    "    key = \"status\";"
    "    label = \"Ready.\";"
    "  }"
    "  : row {"
    "    : button {"
    "      key = \"help\";"
    "      label = \"Help\";"
    "    }"
    "    : button {"
    "      key = \"manager\";"
    "      label = \"Frame manager...\";"
    "    }"
    "    ok_cancel;"
    "  }"
    "}"
    "textframemgr : dialog {"
    "  label = \"Encase - Frame Manager\";"
    "  : list_box {"
    "    key = \"frames\";"
    "    height = 18;"
    "    width = 70;"
    "  }"
    "  : row {"
    "    : button {"
    "      key = \"select\";"
    "      label = \"Select\";"
    "    }"
    "    : button {"
    "      key = \"edit\";"
    "      label = \"Edit style...\";"
    "    }"
    "    : button {"
    "      key = \"refresh\";"
    "      label = \"Refresh\";"
    "    }"
    "    : button {"
    "      key = \"remove\";"
    "      label = \"Remove\";"
    "    }"
    "    : button {"
    "      key = \"scope\";"
    "      label = \"This space / All layouts\";"
    "    }"
    "  }"
    "  : text {"
    "    key = \"mstatus\";"
    "    label = \"Ready.\";"
    "  }"
    "  : row {"
    "    : button {"
    "      key = \"close\";"
    "      label = \"Close\";"
    "      is_default = true;"
    "    }"
    "  }"
    "}"
  )
)
;;; DCL-END

;;; ---------------------------------------------------------------------------
;;; Constants and defaults
;;; ---------------------------------------------------------------------------
(setq *tf-text-app* "TEXTFRAMER"
      *tf-frame-app* "TEXTFRAMER_FRAME"
      *tf-opts-app* "TEXTFRAMER_OPTS"
      *tf-aux-app* "TEXTFRAMER_AUX"
      *tf-group-app* "TEXTFRAMER_GROUP"
      *tf-lock-layer* "TEXT-FRAME-LOCK"
      *tf-marker* "TEXTFRAMER_LISP"
      *tf-build* "2026.12.18.1"
      *tf-pi* (* 4.0 (atan 1.0))
      *tf-2pi* (* 8.0 (atan 1.0))
      *tf-max-layer* 128
      *tf-busy* nil
      *tf-pending* nil
      *tf-pending-frame* nil
      *tf-command-active* nil
      *tf-pending-erase* nil
      *tf-pending-group* nil
      *tf-preview-style* nil
      *tf-preview-aspect* 2.6
      *tf-preview-height* 2.5
      *tf-auto-frame* nil
      *tf-auto-rules* nil
      *tf-auto-before* nil
      *tf-auto-command* nil
      *tf-auto-armed* nil
      *tf-auto-known* nil
      *tf-auto-space* nil
      *tf-update-default-feed*
        "https://raw.githubusercontent.com/learnerarchitecture-debug/encase/main/update.txt"
      *tf-update-channel-name* "Built-in update channel"
      *tf-update-feed* *tf-update-default-feed*
      *tf-update-target* ""
      *tf-update-auto* t
      *tf-update-staged* nil
      *tf-update-message* nil
      *tf-handles-error* nil
      *tf-auto-space* nil
      *tf-anno-refresh* t
      *tf-anno-pending* nil
      *tf-frames-hidden* nil
      *tf-last-annoscale* nil
      *tf-manager-rows* nil
      *tf-manager-index* 0
      *tf-manager-all* nil
      *tf-manager-message* nil
      *tf-in-manager* nil
      *tf-dialog-save-default* nil
      *tf-preview-text* nil
      *tf-preset-names* nil
      *tf-preset-styles* nil
      *tf-extended* nil
      *tf-fill-types* "HATCH,WIPEOUT"
      *tf-frame-types* "LWPOLYLINE,ELLIPSE,CIRCLE,HATCH,WIPEOUT"
      *tf-text-types* "TEXT,MTEXT,ATTRIB,ATTDEF"
      *tf-extended-types* "ACAD_TABLE,MULTILEADER,INSERT"
      *tf-shape-names* '("Rectangle" "Rounded rectangle" "Chamfered rectangle"
                         "Pill" "Ellipse" "Circle" "Tag" "Cloud" "Callout")
      *tf-bulge-quarter* 0.4142135623730951
      *tf-color-acis* '(256 7 1 2 3 4 5 6 8 9)
      *tf-color-names* '("By layer" "White / black" "Red" "Yellow" "Green"
                         "Cyan" "Blue" "Magenta" "Grey" "Light grey")
      *tf-lw-mms* '(-1.0 0.09 0.13 0.15 0.18 0.20 0.25 0.30 0.35 0.40
                    0.50 0.60 0.70 0.80 1.00 1.20 1.40 2.00)
      *tf-lw-names* '("By layer" "0.09 mm" "0.13 mm" "0.15 mm" "0.18 mm"
                      "0.20 mm" "0.25 mm" "0.30 mm" "0.35 mm" "0.40 mm"
                      "0.50 mm" "0.60 mm" "0.70 mm" "0.80 mm" "1.00 mm"
                      "1.20 mm" "1.40 mm" "2.00 mm")
      *tf-bg-names* '("None" "Solid fill" "Wipeout mask" "Pattern hatch" "Gradient fill")
      *tf-default-options*
        '(("PADMODE" . 0)
          ("PADL" . nil)
          ("PADR" . nil)
          ("PADT" . nil)
          ("PADB" . nil)
          ("DOUBLE" . 0.0)
          ("SHADOWX" . 0.0)
          ("SHADOWY" . 0.0)
          ("LT" . "ByLayer")
          ("LTS" . 1.0)
          ("TC" . -1)
          ("TRANS" . -1)
          ("BG" . 0)
          ("BGC" . 7)
          ("BGPAT" . "ANSI31")
          ("BGSCALE" . 1.0)
          ("BGANGLE" . 0.0)
          ("GRADNAME" . "LINEAR")
          ("LOCK" . 0)
          ("UNIT" . 0))
      *tf-style* (list 0 0.35 35.0 1 256 -1.0 1 "TEXT-FRAME"
                      *tf-default-options*)
      *tf-links* nil)

;;; ---------------------------------------------------------------------------
;;; Small helpers
;;; ---------------------------------------------------------------------------
(defun tf-clamp (value minimum maximum)
  (max minimum (min maximum value))
)

(defun tf-trailing-slash-p (text / last-char)
  (if (> (strlen text) 0)
    (progn
      (setq last-char (substr text (strlen text) 1))
      (or (= last-char "\\") (= last-char "/"))
    )
    nil
  )
)

(defun tf-split (text separator / result current code)
  (setq result nil current "")
  (foreach code (vl-string->list text)
    (if (= code separator)
      (setq result (cons current result) current "")
      (setq current (strcat current (chr code)))
    )
  )
  (reverse (cons current result))
)

(defun tf-num->str (value / text)
  (setq text (rtos value 2 6))
  (while (vl-string-search "," text)
    (setq text (vl-string-subst "." "," text))
  )
  (if (vl-string-search "." text)
    (progn
      (while (and (> (strlen text) 0) (= (substr text (strlen text) 1) "0"))
        (setq text (substr text 1 (1- (strlen text))))
      )
      (if (and (> (strlen text) 0) (= (substr text (strlen text) 1) "."))
        (setq text (substr text 1 (1- (strlen text))))
      )
    )
  )
  (if (or (= text "") (= text "-0")) "0" text)
)

(defun tf-index-of (value items / index found)
  (setq index 0 found nil)
  (foreach item items
    (if (and (null found) (equal item value))
      (setq found index)
    )
    (setq index (1+ index))
  )
  (if found found 0)
)

(defun tf-style-set (style index value / result item position)
  (setq result nil position 0)
  (foreach item style
    (setq result (cons (if (= position index) value item) result))
    (setq position (1+ position))
  )
  (reverse result)
)

(defun tf-remove-nth (index items / result position item)
  (setq result nil position 0)
  (foreach item items
    (if (/= position index)
      (setq result (cons item result)))
    (setq position (1+ position)))
  (reverse result)
)

(defun tf-join (items separator / result)
  (setq result "")
  (foreach item items
    (setq result
      (if (= result "")
        item
        (strcat result separator item)))
  )
  result
)

(defun tf-alist-set (key value items / result pair)
  (setq result nil)
  (foreach pair items
    (if (not (equal (car pair) key))
      (setq result (cons pair result)))
  )
  (if value (setq result (cons (cons key value) result)))
  (reverse result)
)

(defun tf-option-value->str (value)
  (cond
    ((null value) "")
    ((numberp value) (tf-num->str value))
    ((= (type value) 'STR) (vl-string-translate ";=" "__" value))
    (t (vl-princ-to-string value))
  )
)

(defun tf-option-int (value fallback minimum maximum / result)
  (setq result (if (numberp value) (fix value) fallback))
  (if (or (< result minimum) (> result maximum)) fallback result)
)

(defun tf-option-real (value fallback minimum maximum / result)
  (setq result (if (numberp value) (float value) fallback))
  (if (or (< result minimum) (> result maximum))
    fallback
    result)
)

(defun tf-option-coerce-number (value)
  (cond
    ((numberp value) value)
    ((tf-text-p value) (atof value))
    (t nil))
)

(defun tf-options-normalize (options / value result pair)
  (setq result nil)
  (foreach pair *tf-default-options*
    (setq value (cdr (assoc (car pair) options)))
    ;; Values decoded from XData, INI files, and presets arrive as strings.
    ;; Coerce everything except names before validating.
    (if (not (member (car pair) '("LT" "BGPAT" "GRADNAME")))
      (setq value (tf-option-coerce-number value)))
    (cond
      ((= (car pair) "PADMODE")
       (setq value (if (= value 1) 1 0)))
      ((member (car pair) '("PADL" "PADR" "PADT" "PADB"))
       (if (not (numberp value))
         (setq value nil)
         (setq value (tf-clamp value 0.0 10000.0))))
      ((= (car pair) "DOUBLE")
       (setq value (tf-option-real value 0.0 0.0 10000.0)))
      ((member (car pair) '("SHADOWX" "SHADOWY"))
       (setq value (tf-option-real value 0.0 -10000.0 10000.0)))
      ((= (car pair) "LT")
       (if (not (tf-text-p value)) (setq value "ByLayer"))
       (setq value (tf-trim value))
       (if (= value "") (setq value "ByLayer"))
       (if (> (strlen value) 64) (setq value (substr value 1 64))))
      ((= (car pair) "LTS")
       (setq value (tf-option-real value 1.0 0.01 100.0)))
      ((= (car pair) "TC")
       (setq value (tf-option-int value -1 -1 16777215)))
      ((= (car pair) "TRANS")
       (setq value (tf-option-int value -1 -1 90)))
      ((= (car pair) "BG")
       (setq value (tf-option-int value 0 0 4)))
      ((= (car pair) "BGC")
       (setq value (tf-option-int value 7 1 256)))
      ((= (car pair) "BGPAT")
       (if (not (tf-text-p value)) (setq value "ANSI31"))
       (setq value (tf-trim value))
       (if (= value "") (setq value "ANSI31"))
       (if (> (strlen value) 34) (setq value (substr value 1 34))))
      ((= (car pair) "BGSCALE")
       (setq value (tf-option-real value 1.0 0.01 1000.0)))
      ((= (car pair) "BGANGLE")
       (setq value (tf-option-real value 0.0 -360.0 360.0)))
      ((= (car pair) "GRADNAME")
       (if (not (tf-text-p value)) (setq value "LINEAR"))
       (setq value (strcase (tf-trim value)))
       (if (= value "") (setq value "LINEAR"))
       (if (> (strlen value) 34) (setq value (substr value 1 34))))
      ((= (car pair) "LOCK")
       (setq value (if (= value 1) 1 0)))
      ((= (car pair) "UNIT")
       (setq value (tf-option-int value 0 0 24)))
    )
    (setq result (cons (cons (car pair) value) result))
  )
  (reverse result)
)

(defun tf-style-options (style)
  (tf-options-normalize (nth 8 style))
)

(defun tf-style-with-options (style options)
  (tf-style-normalize (append (list (nth 0 style) (nth 1 style) (nth 2 style)
                                    (nth 3 style) (nth 4 style) (nth 5 style)
                                    (nth 6 style) (nth 7 style))
                              (list options)))
)

(defun tf-opt (style key / pair default)
  (setq pair (assoc key (nth 8 style)))
  (if pair
    (cdr pair)
    (cdr (assoc key *tf-default-options*)))
)

(defun tf-opt-set (style key value)
  (tf-style-with-options style (tf-alist-set key value (tf-style-options style)))
)

;;; Absolute spacing is stored in the drawing unit of the drawing that saved
;;; it. The UNIT option records that unit, so a style moved to a drawing with
;;; a different INSUNITS keeps the same physical spacing automatically.
(defun tf-safe-getvar (name / value)
  (setq value (vl-catch-all-apply 'getvar (list name)))
  (if (vl-catch-all-error-p value) nil value)
)

(defun tf-unit-mm-per (code)
  (cond
    ((= code 1) 25.4)
    ((= code 2) 304.8)
    ((= code 3) 1609344.0)
    ((= code 4) 1.0)
    ((= code 5) 10.0)
    ((= code 6) 1000.0)
    ((= code 7) 1000000.0)
    ((= code 8) 0.0000254)
    ((= code 9) 0.0254)
    ((= code 10) 914.4)
    ((= code 11) 0.0000001)
    ((= code 12) 0.000001)
    ((= code 13) 0.001)
    ((= code 14) 100.0)
    ((= code 15) 10000.0)
    ((= code 16) 100000.0)
    ((= code 17) 1000000000000.0)
    ((= code 18) 149597870700000.0)
    ((= code 19) 9460730472580800000.0)
    ((= code 20) 30856775814913700000.0)
    ((= code 21) 304.8006096012192)
    ((= code 22) 25.4000508001016)
    ((= code 23) 914.4018288036576)
    ((= code 24) 1609347.218694437)
    (t 1.0))
)

(defun tf-unit-name-for (code)
  (cond
    ((= code 0) "unit")
    ((= code 1) "in")
    ((= code 2) "ft")
    ((= code 3) "mi")
    ((= code 4) "mm")
    ((= code 5) "cm")
    ((= code 6) "m")
    ((= code 7) "km")
    ((= code 8) "microinch")
    ((= code 9) "mil")
    ((= code 10) "yd")
    ((= code 11) "angstrom")
    ((= code 12) "nm")
    ((= code 13) "micron")
    ((= code 14) "dm")
    ((= code 15) "dam")
    ((= code 16) "hm")
    ((= code 17) "Gm")
    ((= code 18) "AU")
    ((= code 19) "ly")
    ((= code 20) "pc")
    ((= code 21) "US survey ft")
    ((= code 22) "US survey in")
    ((= code 23) "US survey yd")
    ((= code 24) "US survey mi")
    (t "unit"))
)

(defun tf-current-unit-code (/ ins measurement)
  (setq ins (tf-safe-getvar "INSUNITS"))
  (cond
    ((and (numberp ins) (>= ins 1) (<= ins 24)) (fix ins))
    (t
     (setq measurement (tf-safe-getvar "MEASUREMENT"))
     (cond
       ((and (numberp measurement) (= (fix measurement) 0)) 1)
       ((and (numberp measurement) (= (fix measurement) 1)) 4)
       (t 0))))
)

(defun tf-unit-info (/ code ins measurement)
  (setq code (tf-current-unit-code)
        ins (tf-safe-getvar "INSUNITS")
        measurement (tf-safe-getvar "MEASUREMENT"))
  (list code
        (tf-unit-mm-per code)
        (tf-unit-name-for code)
        (cond
          ((and (numberp ins) (>= ins 1) (<= ins 24))
           (strcat "INSUNITS=" (itoa (fix ins))))
          ((and (numberp measurement) (= (fix measurement) 0))
           "unitless, MEASUREMENT=0")
          ((and (numberp measurement) (= (fix measurement) 1))
           "unitless, MEASUREMENT=1")
          (t "unitless"))))


(defun tf-unit-description (/ info)
  (setq info (tf-unit-info))
  (strcat (nth 2 info) " (" (nth 3 info) ")")
)

(defun tf-unit-conversion (from-code / to-code)
  (setq to-code (tf-current-unit-code))
  (if (or (null from-code)
          (not (numberp from-code))
          (= (fix from-code) 0)
          (= to-code 0)
          (= (fix from-code) to-code))
    1.0
    (/ (tf-unit-mm-per (fix from-code)) (tf-unit-mm-per to-code)))
)

(defun tf-style-unit-scale (style)
  (if (= (tf-opt style "PADMODE") 1)
    (tf-unit-conversion (tf-opt style "UNIT"))
    1.0)
)

(defun tf-style-display-absolute (style value)
  (* value (tf-unit-conversion (tf-opt style "UNIT")))
)

(defun tf-style-padding (style text-height / mode base pl pr pt pb scale)
  (setq mode (tf-opt style "PADMODE")
        base (nth 1 style)
        pl (tf-opt style "PADL")
        pr (tf-opt style "PADR")
        pt (tf-opt style "PADT")
        pb (tf-opt style "PADB")
        scale (tf-style-unit-scale style))
  (if (null pl) (setq pl base))
  (if (null pr) (setq pr base))
  (if (null pt) (setq pt base))
  (if (null pb) (setq pb base))
  (if (= mode 0)
    (setq pl (* pl text-height)
          pr (* pr text-height)
          pt (* pt text-height)
          pb (* pb text-height))
    (setq pl (* pl scale)
          pr (* pr scale)
          pt (* pt scale)
          pb (* pb scale)))
  (list (max 0.0 pl) (max 0.0 pr) (max 0.0 pt) (max 0.0 pb))
)

(defun tf-style-gap (style text-height / gap)
  (setq gap (tf-opt style "DOUBLE"))
  (if (= (tf-opt style "PADMODE") 0)
    (* gap text-height)
    (* gap (tf-style-unit-scale style)))
)

;;; Shadow offsets are always drawing units, independent of PADMODE, so they
;;; are converted to the current unit even when padding is relative.
(defun tf-style-shadow (style / x y scale)
  (setq x (tf-opt style "SHADOWX")
        y (tf-opt style "SHADOWY")
        scale (tf-unit-conversion (tf-opt style "UNIT")))
  (list (* x scale) (* y scale))
)

(defun tf-options-encode (style / result pair)
  (setq result nil)
  (foreach pair (tf-style-options style)
    (if (not (equal (cdr pair) (cdr (assoc (car pair) *tf-default-options*))))
      (setq result
        (cons (strcat (car pair) "=" (tf-option-value->str (cdr pair)))
              result))))
  (tf-join (reverse result) ";")
)

(defun tf-options-decode (text / result parts pair position key value)
  (setq result nil)
  (if (tf-text-p text)
    (foreach part (tf-split text 59)
      (setq position (vl-string-search "=" part))
      (if position
        (progn
          (setq key (strcase (tf-trim (substr part 1 position)))
                value (tf-trim (substr part (+ position 2))))
          (if (/= key "")
            (setq result (cons (cons key value) result)))))))
  (reverse result)
)

(defun tf-options-decode-list (strings / result text)
  (setq result nil)
  (foreach text strings
    (setq result (append result (tf-options-decode text))))
  result
)

(defun tf-options-strings (style / result pair value)
  (setq result nil)
  (foreach pair (tf-style-options style)
    (setq value (cdr pair))
    (if (not (equal value (cdr (assoc (car pair) *tf-default-options*))))
      (setq result
        (cons (strcat (car pair) "=" (tf-option-value->str value)) result))))
  (reverse result)
)

(defun tf-style-encode (style / layer)
  (setq style (tf-style-normalize style))
  (setq layer (vl-string-translate "|\r\n" "___" (nth 7 style)))
  (strcat
    (itoa (nth 0 style)) "|"
    (tf-num->str (nth 1 style)) "|"
    (tf-num->str (nth 2 style)) "|"
    (itoa (nth 3 style)) "|"
    (itoa (nth 4 style)) "|"
    (tf-num->str (nth 5 style)) "|"
    (itoa (nth 6 style)) "|"
    layer "|"
    (tf-options-encode style))
)

(defun tf-style-decode (text / parts options)
  (if (tf-text-p text)
    (progn
      (setq parts (tf-split text 124))
      (if (>= (length parts) 8)
        (tf-style-normalize
          (list
            (atoi (nth 0 parts))
            (atof (nth 1 parts))
            (atof (nth 2 parts))
            (if (= (nth 3 parts) "0") 0 1)
            (atoi (nth 4 parts))
            (atof (nth 5 parts))
            (if (= (nth 6 parts) "0") 0 1)
            (nth 7 parts)
            (tf-options-decode (if (>= (length parts) 9) (nth 8 parts) ""))))
        nil))
    nil)
)

(defun tf-text-p (value)
  (and value (= (type value) 'STR))
)

(defun tf-trim (text)
  (vl-string-trim " \t\r\n" text)
)

(defun tf-style-normalize (style / shape padding amount matchrot color lw uselayer layer options)
  (setq shape (nth 0 style)
        padding (nth 1 style)
        amount (nth 2 style)
        matchrot (nth 3 style)
        color (nth 4 style)
        lw (nth 5 style)
        uselayer (nth 6 style)
        layer (nth 7 style)
        options (tf-options-normalize (nth 8 style)))
  (if (not (member shape '(0 1 2 3 4 5 6 7 8))) (setq shape 0))
  (if (not (numberp padding)) (setq padding 0.35))
  (if (not (numberp amount)) (setq amount 35.0))
  (if (not (numberp lw)) (setq lw -1.0))
  (if (not (numberp color)) (setq color 256))
  (if (not (tf-text-p layer)) (setq layer "TEXT-FRAME"))
  ;; Relative padding is a multiple of text height and stays small. Absolute
  ;; padding is expressed in drawing units and shares the per-side range.
  (setq padding (tf-clamp padding 0.0
                          (if (= (cdr (assoc "PADMODE" options)) 1)
                            10000.0
                            5.0))
        amount (tf-clamp amount 0.0 100.0)
        matchrot (if (= matchrot 1) 1 0)
        uselayer (if (= uselayer 1) 1 0)
        color (fix color))
  (if (or (< color 1) (> color 256)) (setq color 256))
  (if (< lw 0.0) (setq lw -1.0) (setq lw (tf-clamp lw 0.0 2.11)))
  (setq layer (tf-trim layer))
  (if (= layer "") (setq layer "TEXT-FRAME"))
  (if (> (strlen layer) *tf-max-layer*)
    (setq layer (tf-trim (substr layer 1 *tf-max-layer*)))
  )
  (list shape padding amount matchrot color lw uselayer layer options)
)

;;; ---------------------------------------------------------------------------
;;; Settings (%APPDATA%\TextFramer\lisp-settings.ini)
;;; ---------------------------------------------------------------------------
(defun tf-settings-dir (/ base)
  (setq base (getenv "APPDATA"))
  (if (or (null base) (= base ""))
    (setq base (getvar "TEMPPREFIX"))
  )
  (if (or (null base) (= base ""))
    (setq base ".")
  )
  (if (not (tf-trailing-slash-p base))
    (setq base (strcat base "\\"))
  )
  (strcat base "TextFramer")
)

(defun tf-settings-path ()
  (strcat (tf-settings-dir) "\\lisp-settings.ini")
)

(defun tf-autorule-encode (rule / layer textstyle preset)
  (setq layer (vl-string-translate "|\r\n" "___" (tf-trim (if (nth 0 rule) (nth 0 rule) "*")))
        textstyle (vl-string-translate "|\r\n" "___" (tf-trim (if (nth 1 rule) (nth 1 rule) "*")))
        preset (vl-string-translate "|\r\n" "___" (tf-trim (if (nth 2 rule) (nth 2 rule) ""))))
  (strcat layer "|" textstyle "|" preset)
)

(defun tf-autorule-decode (text / parts layer textstyle preset)
  (if (tf-text-p text)
    (progn
      (setq parts (tf-split text 124))
      (if (>= (length parts) 3)
        (progn
          (setq layer (tf-trim (nth 0 parts))
                textstyle (tf-trim (nth 1 parts))
                preset (tf-trim (tf-join (cddr parts) "|")))
          (if (= layer "") (setq layer "*"))
          (if (= textstyle "") (setq textstyle "*"))
          (list layer textstyle preset))
        nil))
    nil)
)

(defun tf-load-settings (/ path file line position key value style options
                          rules feed target auto rule)
  (setq style *tf-style*
        options nil
        rules nil
        feed *tf-update-feed*
        target *tf-update-target*
        auto *tf-update-auto*
        path (tf-settings-path)
        file (open path "r"))
  (if file
    (progn
      (while (setq line (read-line file))
        (setq position (vl-string-search "=" line))
        (if position
          (progn
            (setq key (strcase (tf-trim (substr line 1 position))))
            (setq value (tf-trim (substr line (+ position 2))))
            (cond
              ((= key "SHAPE") (setq style (tf-style-set style 0 (atoi value))))
              ((= key "PADDING") (setq style (tf-style-set style 1 (atof value))))
              ((= key "AMOUNT") (setq style (tf-style-set style 2 (atof value))))
              ((= key "MATCHROTATION") (setq style (tf-style-set style 3 (if (= value "0") 0 1))))
              ((= key "COLOR") (setq style (tf-style-set style 4 (atoi value))))
              ((= key "LINEWEIGHT") (setq style (tf-style-set style 5 (atof value))))
              ((= key "USETEXTLAYER") (setq style (tf-style-set style 6 (if (= value "0") 0 1))))
              ((= key "LAYER") (setq style (tf-style-set style 7 value)))
              ((= key "OPTIONS") (setq options (tf-options-decode value)))
              ((= key "AUTOFRAMENEW") (setq *tf-auto-frame* (= value "1")))
              ((= key "ANNOREFRESH") (setq *tf-anno-refresh* (= value "1")))
              ((= key "FRAMESHIDDEN") (setq *tf-frames-hidden* (= value "1")))
              ((= key "EXTENDED") (setq *tf-extended* (= value "1")))
              ((= key "AUTORULE")
               (setq rule (tf-autorule-decode value))
               (if rule (setq rules (append rules (list rule)))))
              ((= key "UPDATEFEED") (setq feed value))
              ((= key "UPDATETARGET") (setq target value))
              ((= key "AUTOUPDATE") (setq auto (= value "1")))
            )
          )
        )
      )
      (close file)
    )
  )
  (if options (setq style (tf-style-set style 8 options)))
  (if (tf-text-blank-p feed)
    (setq feed *tf-update-default-feed*))
  (setq *tf-style* (tf-style-normalize style)
        *tf-auto-rules* rules
        *tf-update-feed* (if (tf-text-p feed) feed *tf-update-default-feed*)
        *tf-update-target* (if (tf-text-p target) target "")
        *tf-update-auto* (if auto t nil))
)

(defun tf-save-settings (style / file)
  (if (not (vl-file-directory-p (tf-settings-dir)))
    (vl-catch-all-apply 'vl-mkdir (list (tf-settings-dir)))
  )
  (setq style (tf-style-normalize style))
  (setq file (open (tf-settings-path) "w"))
  (if file
    (progn
      (write-line (strcat "Shape=" (itoa (nth 0 style))) file)
      (write-line (strcat "Padding=" (tf-num->str (nth 1 style))) file)
      (write-line (strcat "Amount=" (tf-num->str (nth 2 style))) file)
      (write-line (strcat "MatchRotation=" (itoa (nth 3 style))) file)
      (write-line (strcat "Color=" (itoa (nth 4 style))) file)
      (write-line (strcat "LineWeight=" (tf-num->str (nth 5 style))) file)
      (write-line (strcat "UseTextLayer=" (itoa (nth 6 style))) file)
      (write-line (strcat "Layer=" (nth 7 style)) file)
      (write-line (strcat "Options=" (tf-options-encode style)) file)
      (write-line (strcat "AutoFrameNew=" (if *tf-auto-frame* "1" "0")) file)
      (write-line (strcat "AnnoRefresh=" (if *tf-anno-refresh* "1" "0")) file)
      (write-line (strcat "FramesHidden=" (if *tf-frames-hidden* "1" "0")) file)
      (write-line (strcat "Extended=" (if *tf-extended* "1" "0")) file)
      (foreach rule *tf-auto-rules*
        (write-line (strcat "AutoRule=" (tf-autorule-encode rule)) file))
      (write-line (strcat "UpdateFeed=" *tf-update-feed*) file)
      (write-line (strcat "UpdateTarget=" *tf-update-target*) file)
      (write-line (strcat "AutoUpdate=" (if *tf-update-auto* "1" "0")) file)
      (close file)
      t
    )
    nil
  )
)

;;; ---------------------------------------------------------------------------
;;; Drawing defaults and named presets
;;; ---------------------------------------------------------------------------
(defun tf-drawing-default-get (/ value result)
  (setq value (vl-catch-all-apply 'vlax-ldata-get (list "ENCASE" "DEFAULT")))
  (cond
    ((or (vl-catch-all-error-p value) (null value)) nil)
    ;; Current builds store the style in the same encoded string as a preset.
    ;; Strings survive hosts whose LData cannot round-trip nested lists.
    ((tf-text-p value) (tf-style-decode value))
    ((and (listp value)
          (= (length value) 1)
          (tf-text-p (car value)))
     (tf-style-decode (car value)))
    ;; Older builds stored the normalized style list directly.
    ((listp value)
     (setq result (vl-catch-all-apply 'tf-style-normalize (list value)))
     (if (vl-catch-all-error-p result) nil result))
    (t nil))
)

(defun tf-drawing-default-set (style / result)
  (setq result
    (vl-catch-all-apply 'vlax-ldata-put
      (list "ENCASE" "DEFAULT" (tf-style-encode style))))
  (and result (not (vl-catch-all-error-p result)))
)

(defun tf-drawing-default-clear (/ result)
  (setq result
    (vl-catch-all-apply 'vlax-ldata-delete (list "ENCASE" "DEFAULT")))
  (or (not (vl-catch-all-error-p result)) t)
)

(defun tf-load-drawing-default (/ style)
  (setq style (tf-drawing-default-get))
  (if style (setq *tf-style* style))
  style
)

(defun tf-presets-path ()
  (strcat (tf-settings-dir) "\\presets.ini")
)

(defun tf-preset-index (name / index found)
  (setq index 0 found nil)
  (foreach item *tf-preset-names*
    (if (and (null found) (equal (strcase item) (strcase name)))
      (setq found index))
    (setq index (1+ index)))
  found
)

(defun tf-load-presets (/ file line position name encoded style)
  (setq *tf-preset-names* nil *tf-preset-styles* nil)
  (setq file (open (tf-presets-path) "r"))
  (if file
    (progn
      (while (setq line (read-line file))
        (setq position (vl-string-search "\t" line))
        (if position
          (progn
            (setq name (tf-trim (substr line 1 position)))
            (setq encoded (substr line (+ position 2)))
            (setq style (tf-style-decode encoded))
            (if (and (/= name "") style)
              (progn
                (setq *tf-preset-names* (append *tf-preset-names* (list name)))
                (setq *tf-preset-styles*
                  (append *tf-preset-styles* (list style))))))))
      (close file)))
  t
)

(defun tf-save-presets (/ file names styles name style)
  (if (not (vl-file-directory-p (tf-settings-dir)))
    (vl-catch-all-apply 'vl-mkdir (list (tf-settings-dir))))
  (setq file (open (tf-presets-path) "w"))
  (if file
    (progn
      (setq names *tf-preset-names* styles *tf-preset-styles*)
      (while (and names styles)
        (setq name (car names) style (car styles))
        (write-line (strcat name "\t" (tf-style-encode style)) file)
        (setq names (cdr names) styles (cdr styles)))
      (close file)
      t)
    nil)
)

(defun tf-preset-add (name style / index names styles)
  (setq name (tf-trim name))
  (if (/= name "")
    (progn
      (setq index (tf-preset-index name))
      (setq names *tf-preset-names* styles *tf-preset-styles*)
      (if index
        (progn
          (setq names (tf-remove-nth index names))
          (setq styles (tf-remove-nth index styles))))
      (setq *tf-preset-names* (append names (list name)))
      (setq *tf-preset-styles* (append styles (list (tf-style-normalize style))))
      (tf-save-presets)))
  (tf-preset-index name)
)

(defun tf-preset-get (name / index)
  (setq index (tf-preset-index name))
  (if index (nth index *tf-preset-styles*) nil)
)

(defun tf-preset-delete (name / index)
  (setq index (tf-preset-index name))
  (if index
    (progn
      (setq *tf-preset-names* (tf-remove-nth index *tf-preset-names*))
      (setq *tf-preset-styles* (tf-remove-nth index *tf-preset-styles*))
      (tf-save-presets)
      t)
    nil)
)

;;; ---------------------------------------------------------------------------
;;; Target selection helpers
;;; ---------------------------------------------------------------------------
(defun tf-target-types ()
  (if *tf-extended*
    (strcat *tf-text-types* "," *tf-extended-types*)
    *tf-text-types*)
)

(defun tf-auto-types ()
  (if *tf-extended*
    (strcat *tf-text-types* "," *tf-extended-types*)
    "TEXT,MTEXT")
)

(defun tf-selection-list (selection / index result)
  (setq result nil index 0)
  (if selection
    (repeat (sslength selection)
      (setq result (cons (ssname selection index) result))
      (setq index (1+ index))))
  (reverse result)
)

(defun tf-targets-in-space (space / selection)
  (setq selection
    (vl-catch-all-apply 'ssget
      (list "_X" (list (cons 0 (tf-target-types)) (cons 410 space)))))
  (if (vl-catch-all-error-p selection) (setq selection nil))
  (tf-selection-list selection)
)

(defun tf-all-targets (/ result space)
  (setq result nil)
  (foreach space (tf-layout-names)
    (setq result (append result (tf-targets-in-space space))))
  result
)

(defun tf-linked-entities-in-space (space / selection result entity)
  (setq selection
    (vl-catch-all-apply 'ssget
      (list "_X" (list (cons 410 space)))))
  (if (vl-catch-all-error-p selection) (setq selection nil))
  (setq result nil)
  (foreach entity (tf-selection-list selection)
    (if (tf-read-style entity)
      (setq result (cons entity result))))
  (reverse result)
)

(defun tf-framed-targets-in-space (space / result entity owner parts)
  (setq result nil)
  (foreach entity (tf-targets-in-space space)
    (if (tf-read-style entity)
      (setq result (cons entity result))))
  ;; Frame owners also cover group primaries and arbitrary framed objects.
  (foreach entity (tf-frame-entities-in-space space)
    (setq owner (tf-read-xdata-string entity *tf-frame-app*))
    (if owner
      (progn
        (setq parts (tf-owner-prefix-and-handle owner))
        (if (and (equal (car parts) "F1") (cadr parts))
          (progn
            (setq entity (handent (cadr parts)))
            (if (and entity
                     (not (tf-erased-p entity))
                     (not (member entity result))
                     (tf-read-style entity))
              (setq result (cons entity result))))))))
  (reverse result)
)

(defun tf-framed-all-targets (/ result space)
  (setq result nil)
  (foreach space (tf-layout-names)
    (setq result (append result (tf-framed-targets-in-space space))))
  result
)

(defun tf-framed-targets-in-current ()
  (tf-framed-targets-in-space (tf-active-space))
)

;;; ---------------------------------------------------------------------------
;;; Smart auto-frame rules
;;; Rule: (layer-pattern text-style-pattern preset-name)
;;; Patterns use wcmatch wildcards (comma list and ~ negation work too).
;;; The first matching rule applies its preset; with no matching rule the
;;; current style frames the new object.
;;; ---------------------------------------------------------------------------
(defun tf-wildcard-match-p (pattern text / pat value)
  (setq pat (strcase (tf-trim (if (tf-text-p pattern) pattern "*")))
        value (strcase (if (tf-text-p text) text "")))
  (if (= pat "") (setq pat "*"))
  (wcmatch value pat)
)

(defun tf-rule-matches-p (rule entity / data layer text-style)
  (setq data (entget entity))
  (if (null data)
    nil
    (progn
      (setq layer (cdr (assoc 8 data))
            text-style (cdr (assoc 7 data)))
      (and (tf-wildcard-match-p (nth 0 rule) (if (tf-text-p layer) layer ""))
           (tf-wildcard-match-p (nth 1 rule)
                                (if (tf-text-p text-style) text-style ""))))))

(defun tf-rule-style-for-entity (entity / found style preset preset-style)
  (setq found nil style *tf-style*)
  (foreach rule *tf-auto-rules*
    (if (and (null found) (tf-rule-matches-p rule entity))
      (progn
        (setq found t
              preset (tf-trim (if (tf-text-p (nth 2 rule)) (nth 2 rule) "")))
        (if (/= preset "")
          (progn
            (setq preset-style (tf-preset-get preset))
            (if preset-style (setq style preset-style)))))))
  style
)

(defun tf-print-rules (/ index rule preset)
  (if (null *tf-auto-rules*)
    (princ "\nEncase: no auto-frame rules. New text uses the current style.")
    (progn
      (princ "\nEncase auto-frame rules:")
      (setq index 0)
      (foreach rule *tf-auto-rules*
        (setq index (1+ index)
              preset (nth 2 rule))
        (princ (strcat "\n  " (itoa index) ". layer " (nth 0 rule)
                       " / style " (nth 1 rule) " -> "
                       (if (and (tf-text-p preset) (/= (tf-trim preset) ""))
                         preset
                         "(current style)"))))))
  (princ)
)

(defun c:TEXTFRAMEAUTORULE (/ keyword layer textstyle preset targets result style count)
  (tf-load-settings)
  (tf-load-presets)
  (initget "Add List Delete Clear")
  (setq keyword
    (getkword "\nAuto-frame rule [Add/List/Delete/Clear] <List>: "))
  (if (null keyword) (setq keyword "List"))
  (cond
    ((= keyword "List")
     (tf-print-rules))
    ((= keyword "Add")
     (setq layer (getstring T "\nLayer pattern <*>: "))
     (if (= (tf-trim layer) "") (setq layer "*"))
     (setq textstyle (getstring T "\nText style pattern <*>: "))
     (if (= (tf-trim textstyle) "") (setq textstyle "*"))
     (setq preset (getstring T "\nPreset name (blank = current style): "))
     (setq preset (tf-trim preset))
     (if (and (/= preset "") (null (tf-preset-get preset)))
       (progn
         (princ (strcat "\nEncase: preset not found: " preset
                        ". Save it with TEXTFRAMEPRESET first.")))
       (progn
         (setq *tf-auto-rules*
           (append *tf-auto-rules*
                   (list (list (tf-trim layer) (tf-trim textstyle) preset))))
         (tf-save-settings *tf-style*)
         (princ (strcat "\nEncase: auto-frame rule added ("
                        (tf-num->str (length *tf-auto-rules*)) " total).")))))
    ((= keyword "Delete")
     (if (null *tf-auto-rules*)
       (princ "\nEncase: no auto-frame rules.")
       (progn
         (tf-print-rules)
         (setq count (getint "\nRule number to delete: "))
         (if (and count (>= count 1) (<= count (length *tf-auto-rules*)))
           (progn
             (setq *tf-auto-rules* (tf-remove-nth (1- count) *tf-auto-rules*))
             (tf-save-settings *tf-style*)
             (princ "\nEncase: auto-frame rule deleted."))
           (princ "\nEncase: rule not found.")))))
    ((= keyword "Clear")
     (initget "Yes No")
     (if (= (getkword "\nClear all auto-frame rules? [Yes/No] <No>: ") "Yes")
       (progn
         (setq *tf-auto-rules* nil)
         (tf-save-settings *tf-style*)
         (princ "\nEncase: auto-frame rules cleared."))
       (princ "\nEncase: unchanged."))))
  (princ)
)

(defun c:TEXTFRAMERULES ()
  (c:TEXTFRAMEAUTORULE)
)

;;; ---------------------------------------------------------------------------
;;; Owner handle helpers
;;; ---------------------------------------------------------------------------
(defun tf-owner-prefix-and-handle (owner / position)
  (if (tf-text-p owner)
    (progn
      (setq position (vl-string-search "|" owner))
      (if position
        (list (substr owner 1 position) (substr owner (+ position 2)))
        (list "" owner)))
    (list "" nil))
)

(defun tf-owner-handle (owner)
  (cadr (tf-owner-prefix-and-handle owner))
)

(defun tf-short-text (text / result)
  (setq result (if (tf-text-p text) text ""))
  (while (vl-string-search "\\P" result)
    (setq result (vl-string-subst " " "\\P" result)))
  (while (vl-string-search "\\~" result)
    (setq result (vl-string-subst " " "\\~" result)))
  (setq result (vl-string-translate "{}" "  " result))
  (setq result (tf-trim result))
  (if (> (strlen result) 48)
    (setq result (strcat (substr result 1 45) "...")))
  (if (= result "") "<text>" result)
)

;;; ---------------------------------------------------------------------------
;;; Applying and removing a list of targets
;;; ---------------------------------------------------------------------------
(defun tf-entity-content (entity / data target)
  (setq data (entget entity))
  (setq target (tf-read-target entity data))
  (if target (car target) (cdr (assoc 1 data)))
)

(defun tf-first-content (selection / entity)
  (if (and selection (> (sslength selection) 0))
    (progn
      (setq entity (ssname selection 0))
      (tf-entity-content entity))
    nil)
)

(defun tf-style-for-targets (targets / style found link)
  (setq style *tf-style* found nil)
  (foreach entity targets
    (if (null found)
      (progn
        (setq link (tf-read-style entity))
        (if link (setq style (nth 1 link) found t)))))
  style
)

(defun tf-style-from-entity (entity / owner handle text link)
  (setq owner (tf-read-xdata-string entity *tf-frame-app*))
  (if owner
    (progn
      (setq handle (tf-owner-handle owner))
      (setq text (if handle (handent handle) nil))
      (if (and text (not (tf-erased-p text)))
        (setq link (tf-read-style text))))
    (setq link (tf-read-style entity)))
  (if link (nth 1 link) nil)
)

(defun tf-apply-targets (targets style keep-existing / count skipped entity entity-style result
                                                                   seen primary)
  (setq count 0 skipped 0 seen nil)
  (foreach entity targets
    (if (and entity (not (tf-erased-p entity)))
      (progn
        ;; Group members share one frame owned by the group primary.
        (setq primary (tf-group-effective-entity entity))
        (if (not (member primary seen))
          (progn
            (setq seen (cons primary seen)
                  entity primary)
            (setq entity-style
              (if keep-existing
                (progn
                  (setq result (tf-read-style entity))
                  (if result (nth 1 result) style))
                style))
            (tf-manual-clear entity)
            (setq result
              (vl-catch-all-apply 'tf-apply-frame (list entity entity-style)))
            (if (and result (not (vl-catch-all-error-p result)))
              (progn
                (setq count (1+ count))
                (vl-catch-all-apply 'tf-attach-reactor (list entity)))
              (setq skipped (1+ skipped))))))))
  (list count skipped)
)

(defun tf-remove-targets (targets / count skipped result)
  (setq count 0 skipped 0)
  (foreach entity targets
    (if (and entity (not (tf-erased-p entity)))
      (progn
        (setq result
          (vl-catch-all-apply 'tf-remove-text-frame (list entity)))
        (cond
          ((vl-catch-all-error-p result) (setq skipped (1+ skipped)))
          ((eq result 'no-link)
           (vl-catch-all-apply 'tf-detach-reactor (list entity)))
          (result
           (setq count (1+ count))
           (vl-catch-all-apply 'tf-detach-reactor (list entity)))
          (t (setq skipped (1+ skipped)))))))
  (list count skipped)
)

(defun tf-report-apply (label result)
  (princ (strcat "\nEncase: " label ": " (itoa (car result)) " frame(s) applied."))
  (if (> (cadr result) 0)
    (princ (strcat "\nEncase: skipped " (itoa (cadr result))
                   " locked, empty, or unsupported object(s).")))
  (princ)
)

(defun tf-report-remove (label result)
  (princ (strcat "\nEncase: " label ": " (itoa (car result)) " frame(s) removed."))
  (if (> (cadr result) 0)
    (princ (strcat "\nEncase: skipped " (itoa (cadr result))
                   " locked or failed object(s).")))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Geometry (ported from TextFramer.Core)
;;; ---------------------------------------------------------------------------
(setq *tf-rounded-factor* 3.4142135623730951)

(defun tf-normalize-angle (radians)
  (while (> radians *tf-pi*)
    (setq radians (- radians *tf-2pi*))
  )
  (while (< radians (- *tf-pi*))
    (setq radians (+ radians *tf-2pi*))
  )
  radians
)

(defun tf-normalize-positive (radians)
  (while (< radians 0.0)
    (setq radians (+ radians *tf-2pi*))
  )
  (while (>= radians *tf-2pi*)
    (setq radians (- radians *tf-2pi*))
  )
  radians
)

(defun tf-shape-rectangle (half-width half-height)
  (list
    (list (- half-width) (- half-height))
    (list half-width (- half-height))
    (list half-width half-height)
    (list (- half-width) half-height)
  )
)

(defun tf-arc-points (center radius start-angle end-angle segments / points index angle)
  (setq points nil index 1)
  (while (<= index segments)
    (setq angle (+ start-angle (/ (* (- end-angle start-angle) index) (float segments))))
    (setq points
      (append points
        (list
          (list (+ (car center) (* radius (cos angle)))
                (+ (cadr center) (* radius (sin angle)))))))
    (setq index (1+ index))
  )
  points
)

(defun tf-shape-rounded (half-width half-height padding amount / maximum-radius radius points)
  (setq maximum-radius (min half-width half-height))
  (if (> padding 0.0)
    (setq maximum-radius (min maximum-radius (* padding *tf-rounded-factor*)))
    (setq maximum-radius 0.0)
  )
  (setq radius (min maximum-radius (* (min half-width half-height) amount)))
  (if (<= radius 1e-9)
    (tf-shape-rectangle half-width half-height)
    (progn
      (setq points
        (list
          (list (+ (- half-width) radius) (- half-height))
          (list (- half-width radius) (- half-height))))
      (setq points
        (append points
          (tf-arc-points
            (list (- half-width radius) (+ (- half-height) radius))
            radius (- (/ *tf-pi* 2.0)) 0.0 8)))
      (setq points (append points (list (list half-width (- half-height radius)))))
      (setq points
        (append points
          (tf-arc-points
            (list (- half-width radius) (- half-height radius))
            radius 0.0 (/ *tf-pi* 2.0) 8)))
      (setq points (append points (list (list (+ (- half-width) radius) half-height))))
      (setq points
        (append points
          (tf-arc-points
            (list (+ (- half-width) radius) (- half-height radius))
            radius (/ *tf-pi* 2.0) *tf-pi* 8)))
      (setq points (append points (list (list (- half-width) (+ (- half-height) radius)))))
      (setq points
        (append points
          (tf-arc-points
            (list (+ (- half-width) radius) (+ (- half-height) radius))
            radius *tf-pi* (* *tf-pi* 1.5) 8)))
      points
    )
  )
)

(defun tf-shape-chamfered (half-width half-height padding amount / maximum-chamfer chamfer)
  (setq maximum-chamfer (min half-width half-height))
  (if (> padding 0.0)
    (setq maximum-chamfer (min maximum-chamfer (* padding 2.0)))
    (setq maximum-chamfer 0.0)
  )
  (setq chamfer (min maximum-chamfer (* (min half-width half-height) amount)))
  (if (<= chamfer 1e-9)
    (tf-shape-rectangle half-width half-height)
    (list
      (list (+ (- half-width) chamfer) (- half-height))
      (list (- half-width chamfer) (- half-height))
      (list half-width (+ (- half-height) chamfer))
      (list half-width (- half-height chamfer))
      (list (- half-width chamfer) half-height)
      (list (+ (- half-width) chamfer) half-height)
      (list (- half-width) (- half-height chamfer))
      (list (- half-width) (+ (- half-height) chamfer))
    )
  )
)

(defun tf-ellipse-axes (inner-half-width inner-half-height pad-x pad-y
                        / half-width half-height x-ratio y-ratio required distance clearance)
  (setq half-width (+ inner-half-width (max pad-x 0.0))
        half-height (+ inner-half-height (max pad-y 0.0)))
  (if (and (> half-width 1e-9) (> half-height 1e-9))
    (progn
      (setq x-ratio (/ inner-half-width half-width)
            y-ratio (/ inner-half-height half-height)
            required (sqrt (+ (* x-ratio x-ratio) (* y-ratio y-ratio)))
            clearance (max pad-x pad-y)
            distance (sqrt (+ (* inner-half-width inner-half-width)
                              (* inner-half-height inner-half-height))))
      ;; Start with padding added to both axes, then grow the ellipse until the
      ;; text-box corner has real clearance instead of sitting on the curve.
      (if (and (> distance 1e-9) (> clearance 1e-9))
        (setq required (* required (+ 1.0 (/ clearance distance))))
      )
      (if (> required 1.0)
        (setq half-width (* half-width required)
              half-height (* half-height required))
      )
    )
  )
  (list half-width half-height)
)

(defun tf-shape-ellipse (inner-half-width inner-half-height pad-x pad-y
                         / axes half-width half-height points index angle)
  (setq axes (tf-ellipse-axes inner-half-width inner-half-height pad-x pad-y)
        half-width (car axes)
        half-height (cadr axes))
  (setq points nil index 0)
  (while (< index 72)
    (setq angle (/ (* *tf-2pi* index) 72.0))
    (setq points
      (append points
        (list (list (* half-width (cos angle)) (* half-height (sin angle))))))
    (setq index (1+ index))
  )
  points
)

(defun tf-shape-circle (inner-half-width inner-half-height pad-x pad-y / radius pad points index angle)
  (setq pad (max pad-x pad-y))
  ;; Circumscribe the text box, then add the padding radially. For the
  ;; symmetric padding used by the .NET edition this matches it exactly.
  (setq radius
    (+ (sqrt (+ (* inner-half-width inner-half-width)
                (* inner-half-height inner-half-height)))
       pad))
  (setq points nil index 0)
  (while (< index 72)
    (setq angle (/ (* *tf-2pi* index) 72.0))
    (setq points
      (append points
        (list (list (* radius (cos angle)) (* radius (sin angle))))))
    (setq index (1+ index))
  )
  points
)

(defun tf-shape-tag (half-width half-height inner-half-width inner-half-height padding amount / desired-inset maximum-inset inset)
  (setq desired-inset (* (min half-height (* half-width 0.5)) amount)
        maximum-inset (* half-width 0.45))
  (if (and (> padding 0.0) (> inner-half-height 1e-9))
    (setq maximum-inset (min maximum-inset (/ (* half-height padding) inner-half-height)))
    (setq maximum-inset 0.0)
  )
  (setq maximum-inset (min maximum-inset (* half-height 0.95)))
  (setq inset (min desired-inset maximum-inset))
  (if (<= inset 1e-9)
    (tf-shape-rectangle half-width half-height)
    (list
      (list (- half-width) 0.0)
      (list (+ (- half-width) inset) (- half-height))
      (list (- half-width inset) (- half-height))
      (list half-width 0.0)
      (list (- half-width inset) half-height)
      (list (+ (- half-width) inset) half-height)
    )
  )
)

(defun tf-append-scallop (points start end outward segments / center radius start-angle end-angle ccw-delta mid-angle mid-x mid-y ccw delta index angle)
  (setq center
    (list (/ (+ (car start) (car end)) 2.0)
          (/ (+ (cadr start) (cadr end)) 2.0)))
  (setq radius (/ (distance start end) 2.0))
  (if (> radius 1e-9)
    (progn
      (setq start-angle (atan (- (cadr start) (cadr center)) (- (car start) (car center)))
            end-angle (atan (- (cadr end) (cadr center)) (- (car end) (car center)))
            ccw-delta (tf-normalize-positive (- end-angle start-angle))
            mid-angle (+ start-angle (/ ccw-delta 2.0))
            mid-x (cos mid-angle)
            mid-y (sin mid-angle)
            ccw (>= (+ (* mid-x (car outward)) (* mid-y (cadr outward))) 0.0)
            delta (if ccw ccw-delta (- (tf-normalize-positive (- start-angle end-angle)))))
      (setq index 1)
      (while (<= index segments)
        (setq angle (+ start-angle (* delta (/ (float index) segments))))
        (setq points
          (append points
            (list
              (list (+ (car center) (* radius (cos angle)))
                    (+ (cadr center) (* radius (sin angle)))))))
        (setq index (1+ index))
      )
    )
  )
  points
)

(defun tf-add-cloud-edge (points start end outward target-bump / edge-length count index t0 t1 segment-start segment-end)
  (setq edge-length (distance start end))
  (setq count (fix (+ 0.5 (/ edge-length (max target-bump 1e-6)))))
  (if (< count 2) (setq count 2))
  (if (> count 9) (setq count 9))
  (setq index 0)
  (while (< index count)
    (setq t0 (/ (float index) count)
          t1 (/ (float (1+ index)) count))
    (setq segment-start
      (list (+ (car start) (* (- (car end) (car start)) t0))
            (+ (cadr start) (* (- (cadr end) (cadr start)) t0))))
    (setq segment-end
      (list (+ (car start) (* (- (car end) (car start)) t1))
            (+ (cadr start) (* (- (cadr end) (cadr start)) t1))))
    (setq points (tf-append-scallop points segment-start segment-end outward 7))
    (setq index (1+ index))
  )
  points
)

(defun tf-shape-cloud (half-width half-height amount / minimum-dimension target-bump points)
  (setq minimum-dimension (* 2.0 (min half-width half-height)))
  (setq target-bump (* minimum-dimension (+ 0.22 (* 0.28 amount))))
  (if (<= target-bump 1e-9)
    (setq target-bump (max (* minimum-dimension 0.2) 1e-6))
  )
  (setq points (list (list (- half-width) (- half-height))))
  (setq points (tf-add-cloud-edge points
                 (list (- half-width) (- half-height))
                 (list half-width (- half-height)) '(0.0 -1.0) target-bump))
  (setq points (tf-add-cloud-edge points
                 (list half-width (- half-height))
                 (list half-width half-height) '(1.0 0.0) target-bump))
  (setq points (tf-add-cloud-edge points
                 (list half-width half-height)
                 (list (- half-width) half-height) '(0.0 1.0) target-bump))
  (setq points (tf-add-cloud-edge points
                 (list (- half-width) half-height)
                 (list (- half-width) (- half-height)) '(-1.0 0.0) target-bump))
  points
)

(defun tf-clean-polygon (points / cleaned point)
  (setq cleaned nil)
  (foreach point points
    (if (or (null cleaned) (> (distance point (car cleaned)) 1e-8))
      (setq cleaned (cons point cleaned))
    )
  )
  (setq cleaned (reverse cleaned))
  (if (and (> (length cleaned) 2)
           (<= (distance (car cleaned) (last cleaned)) 1e-8))
    (setq cleaned (reverse (cdr (reverse cleaned))))
  )
  cleaned
)

(defun tf-points-to-vertices (points / result point)
  (setq result nil)
  (foreach point points
    (setq result (cons (list (car point) (cadr point) 0.0) result)))
  (reverse result)
)

(defun tf-rounded-vertices (half-width half-height padding amount / maximum-radius radius bulge)
  (setq maximum-radius (min half-width half-height))
  (if (> padding 0.0)
    (setq maximum-radius (min maximum-radius (* padding *tf-rounded-factor*)))
    (setq maximum-radius 0.0)
  )
  (setq radius (min maximum-radius (* (min half-width half-height) amount)))
  (if (<= radius 1e-9)
    (tf-points-to-vertices (tf-shape-rectangle half-width half-height))
    (progn
      (setq bulge *tf-bulge-quarter*)
      (list
        (list (+ (- half-width) radius) (- half-height) 0.0)
        (list (- half-width radius) (- half-height) bulge)
        (list half-width (+ (- half-height) radius) 0.0)
        (list half-width (- half-height radius) bulge)
        (list (- half-width radius) half-height 0.0)
        (list (+ (- half-width) radius) half-height bulge)
        (list (- half-width) (- half-height radius) 0.0)
        (list (- half-width) (+ (- half-height) radius) bulge)))
  )
)

(defun tf-cloud-vertices (half-width half-height amount / minimum-dimension target-bump vertices edges
                                                               edge start end edge-length count index t0 sx sy)
  (setq minimum-dimension (* 2.0 (min half-width half-height)))
  (setq target-bump (* minimum-dimension (+ 0.22 (* 0.28 amount))))
  (if (<= target-bump 1e-9)
    (setq target-bump (max (* minimum-dimension 0.2) 1e-6))
  )
  (setq edges
    (list
      (list (list (- half-width) (- half-height)) (list half-width (- half-height)))
      (list (list half-width (- half-height)) (list half-width half-height))
      (list (list half-width half-height) (list (- half-width) half-height))
      (list (list (- half-width) half-height) (list (- half-width) (- half-height)))))
  (setq vertices nil)
  (foreach edge edges
    (setq start (car edge)
          end (cadr edge)
          edge-length (distance start end)
          count (fix (+ 0.5 (/ edge-length (max target-bump 1e-6)))))
    (if (< count 2) (setq count 2))
    (if (> count 9) (setq count 9))
    (setq index 0)
    (while (< index count)
      (setq t0 (/ (float index) count)
            sx (+ (car start) (* (- (car end) (car start)) t0))
            sy (+ (cadr start) (* (- (cadr end) (cadr start)) t0)))
      ;; Every scallop is a counter-clockwise semicircle on a CCW polygon,
      ;; so it bulges outward with a bulge of 1.0.
      (setq vertices (cons (list sx sy 1.0) vertices))
      (setq index (1+ index)))
  )
  (reverse vertices)
)

;;; Build the same scalloped cloud when edge counts were already chosen. Used
;;; by manual resizing so the outer bounds can be solved exactly.
(defun tf-cloud-vertices-counts (half-width half-height count-h count-v
                                 / vertices edges edge-index edge start end count index t0 sx sy)
  (setq edges
    (list
      (list (list (- half-width) (- half-height)) (list half-width (- half-height)))
      (list (list half-width (- half-height)) (list half-width half-height))
      (list (list half-width half-height) (list (- half-width) half-height))
      (list (list (- half-width) half-height) (list (- half-width) (- half-height)))))
  (setq vertices nil edge-index 0)
  (foreach edge edges
    (setq start (car edge)
          end (cadr edge)
          count (if (= (rem edge-index 2) 0) count-h count-v)
          index 0)
    (while (< index count)
      (setq t0 (/ (float index) count)
            sx (+ (car start) (* (- (car end) (car start)) t0))
            sy (+ (cadr start) (* (- (cadr end) (cadr start)) t0)))
      ;; Every scallop is a counter-clockwise semicircle on a CCW polygon,
      ;; so it bulges outward with a bulge of 1.0.
      (setq vertices (cons (list sx sy 1.0) vertices))
      (setq index (1+ index)))
    (setq edge-index (1+ edge-index))
  )
  (reverse vertices)
)

(defun tf-callout-vertices (half-width half-height padding amount
                            / tail-length base-left base-right tip-x)
  (setq tail-length (* (min half-width half-height) (+ 0.35 (* 0.65 amount))))
  (if (<= tail-length 1e-9) (setq tail-length (max (* half-height 0.2) 1e-6)))
  (setq base-left (* half-width -0.55)
        base-right (* half-width -0.05)
        tip-x (* half-width -0.80))
  (list
    (list (- half-width) (- half-height) 0.0)
    (list base-left (- half-height) 0.0)
    (list tip-x (- (- half-height) tail-length) 0.0)
    (list base-right (- half-height) 0.0)
    (list half-width (- half-height) 0.0)
    (list half-width half-height 0.0)
    (list (- half-width) half-height 0.0))
)

(defun tf-vertices-to-points (vertices segments / points index count vertex next x y bulge chord theta
                                                    half-theta d mx my ux uy nx ny cx cy radius
                                                    start-angle seg k angle)
  (setq points nil index 0 count (length vertices))
  (while (< index count)
    (setq vertex (nth index vertices)
          x (nth 0 vertex)
          y (nth 1 vertex)
          bulge (nth 2 vertex))
    (setq points (cons (list x y) points))
    (if (and (numberp bulge) (> (abs bulge) 1e-12))
      (progn
        (setq next (nth (rem (1+ index) count) vertices)
              chord (distance (list x y) (list (nth 0 next) (nth 1 next))))
        (if (> chord 1e-12)
          (progn
            (setq theta (* 4.0 (atan bulge))
                  half-theta (/ theta 2.0)
                  ;; Distance from the chord midpoint to the arc centre.
                  d (/ (* chord 0.5 (cos half-theta)) (sin half-theta))
                  mx (/ (+ x (nth 0 next)) 2.0)
                  my (/ (+ y (nth 1 next)) 2.0)
                  ux (/ (- (nth 0 next) x) chord)
                  uy (/ (- (nth 1 next) y) chord)
                  nx (- uy)
                  ny ux
                  cx (+ mx (* nx d))
                  cy (+ my (* ny d))
                  radius (distance (list cx cy) (list x y))
                  start-angle (atan (- y cy) (- x cx))
                  seg (if (and (numberp segments) (>= segments 2)) segments 8)
                  k 1)
            (while (<= k seg)
              (setq angle (+ start-angle (/ (* theta k) (float seg))))
              (setq points (cons (list (+ cx (* radius (cos angle)))
                                       (+ cy (* radius (sin angle)))) points))
              (setq k (1+ k))))))
    )
    (setq index (1+ index))
  )
  (tf-clean-polygon (reverse points))
)

(defun tf-shape-local-profile (shape inner-width inner-height pad-left pad-right pad-top pad-bottom amount
                               / inner-half-width inner-half-height pad-x pad-y shift-x shift-y
                                 detail-padding half-width half-height vertices points kind segments
                                 result vertex point)
  (setq inner-half-width (* 0.5 (max inner-width 1e-9))
        inner-half-height (* 0.5 (max inner-height 1e-9))
        pad-left (max 0.0 pad-left)
        pad-right (max 0.0 pad-right)
        pad-top (max 0.0 pad-top)
        pad-bottom (max 0.0 pad-bottom)
        pad-x (* 0.5 (+ pad-left pad-right))
        pad-y (* 0.5 (+ pad-top pad-bottom))
        shift-x (* 0.5 (- pad-right pad-left))
        shift-y (* 0.5 (- pad-top pad-bottom))
        detail-padding (min pad-left pad-right pad-top pad-bottom)
        half-width (+ inner-half-width pad-x)
        half-height (+ inner-half-height pad-y)
        amount (tf-clamp amount 0.0 100.0))
  (setq amount (/ amount 100.0))
  (cond
    ((= shape 4)
     (setq kind "ELLIPSE"
           points (tf-shape-ellipse inner-half-width inner-half-height pad-x pad-y)
           segments nil))
    ((= shape 5)
     (setq kind "CIRCLE"
           points (tf-shape-circle inner-half-width inner-half-height pad-x pad-y)
           segments nil))
    (t
     (setq kind "POLYLINE"
           segments (if (= shape 7) 7 8)
           vertices
             (cond
               ((= shape 1) (tf-rounded-vertices half-width half-height detail-padding amount))
               ((= shape 2) (tf-points-to-vertices
                              (tf-shape-chamfered half-width half-height detail-padding amount)))
               ((= shape 3) (tf-rounded-vertices half-width half-height detail-padding 1.0))
               ((= shape 6) (tf-points-to-vertices
                              (tf-shape-tag half-width half-height inner-half-width inner-half-height
                                            detail-padding amount)))
               ((= shape 7) (tf-cloud-vertices half-width half-height amount))
               ((= shape 8) (tf-callout-vertices half-width half-height detail-padding amount))
               (t (tf-points-to-vertices (tf-shape-rectangle half-width half-height))))))
  )
  ;; Shift non-uniform padding without changing the frame's centre.
  (if (or (> (abs shift-x) 1e-12) (> (abs shift-y) 1e-12))
    (cond
      (vertices
       (setq result nil)
       (foreach vertex vertices
         (setq result (cons (list (+ (nth 0 vertex) shift-x)
                                  (+ (nth 1 vertex) shift-y)
                                  (nth 2 vertex)) result)))
       (setq vertices (reverse result)))
      (points
       (setq result nil)
       (foreach point points
         (setq result (cons (list (+ (car point) shift-x) (+ (cadr point) shift-y)) result)))
       (setq points (reverse result)))))
  (if vertices
    (setq points (tf-vertices-to-points vertices segments)))
  (list kind points vertices nil nil segments)
)

(defun tf-shape-build (shape inner-width inner-height padding amount)
  (tf-shape-build-xy shape inner-width inner-height padding padding padding padding amount)
)

(defun tf-shape-build-xy (shape inner-width inner-height pad-left pad-right pad-top pad-bottom amount)
  (nth 1 (tf-shape-local-profile shape inner-width inner-height pad-left pad-right
                                 pad-top pad-bottom amount))
)

;;; Manual frame resizing rebuilds each shape from its outer dimensions so
;;; curved shapes keep their true canonical geometry. A pill always uses its
;;; full stadium radius instead of being scaled into an odd polygon.

(defun tf-ellipse-points-axes (half-width half-height / points index angle)
  (setq points nil index 0)
  (while (< index 72)
    (setq angle (/ (* *tf-2pi* index) 72.0))
    (setq points
      (cons (list (* half-width (cos angle)) (* half-height (sin angle))) points))
    (setq index (1+ index))
  )
  (reverse points)
)

(defun tf-circle-points-radius (radius / points index angle)
  (setq points nil index 0)
  (while (< index 72)
    (setq angle (/ (* *tf-2pi* index) 72.0))
    (setq points
      (cons (list (* radius (cos angle)) (* radius (sin angle))) points))
    (setq index (1+ index))
  )
  (reverse points)
)

(defun tf-cloud-edge-count (edge-length target-bump / count)
  (setq count (fix (+ 0.5 (/ edge-length (max target-bump 1e-6)))))
  (if (< count 2) (setq count 2))
  (if (> count 9) (setq count 9))
  count
)

(defun tf-cloud-bump-size (half-width half-height amount / minimum-dimension target-bump)
  (setq minimum-dimension (* 2.0 (min half-width half-height))
        target-bump (* minimum-dimension (+ 0.22 (* 0.28 amount))))
  (if (<= target-bump 1e-9)
    (setq target-bump (max (* minimum-dimension 0.2) 1e-6))
  )
  target-bump
)

;;; Cloud scallops bulge outward beyond the base rectangle. Pick the edge
;;; counts whose semicircle size best matches the cloud rule and solve the
;;; base rectangle so the real scalloped outline matches width x height.
;;; Returns (base-half-width base-half-height count-horizontal count-vertical).
(defun tf-cloud-fit (width height amount / half-w half-h assumed-h assumed-v
                                            denominator base-w base-h target bump-w bump-h
                                            deviation best best-deviation
                                            best-w best-h best-ch best-cv)
  (setq half-w (* 0.5 (max width 1e-6))
        half-h (* 0.5 (max height 1e-6))
        best-deviation nil
        best-w nil)
  (setq assumed-h 2)
  (while (<= assumed-h 9)
    (setq assumed-v 2)
    (while (<= assumed-v 9)
      (setq denominator (- 1.0 (/ 1.0 (* (float assumed-h) (float assumed-v))))
            base-w (/ (- half-w (/ half-h assumed-v)) denominator)
            base-h (/ (- half-h (/ half-w assumed-h)) denominator))
      (if (and (> base-w 1e-6) (> base-h 1e-6))
        (progn
          (setq target (tf-cloud-bump-size base-w base-h amount)
                bump-w (/ base-w assumed-h)
                bump-h (/ base-h assumed-v)
                deviation (max (abs (- bump-w (* 0.5 target)))
                               (abs (- bump-h (* 0.5 target)))))
          (if (or (null best-deviation)
                  (< deviation (- best-deviation 1e-12)))
            (setq best-deviation deviation
                  best-w base-w
                  best-h base-h
                  best-ch assumed-h
                  best-cv assumed-v))))
      (setq assumed-v (1+ assumed-v)))
    (setq assumed-h (1+ assumed-h)))
  ;; Aspect ratios beyond 9:1 cannot be reached while keeping scallop counts
  ;; within the normal 2..9 range; stay valid and keep the dominant dimension.
  (if best-w
    (list best-w best-h best-ch best-cv)
    (if (< half-w half-h)
      (list 1e-6 (max half-h 1e-6) 9 9)
      (list (max half-w 1e-6) 1e-6 9 9)))
)

(defun tf-callout-base-half (width height amount / half-w factor half-h)
  (setq half-w (* 0.5 (max width 1e-6))
        factor (+ 0.35 (* 0.65 amount))
        half-h (/ (max height 1e-6) (+ 2.0 factor)))
  (if (> half-h half-w)
    (setq half-h (/ (- (max height 1e-6) (* factor half-w)) 2.0))
  )
  (if (< half-h 1e-6) (setq half-h 1e-6))
  (list half-w half-h)
)

(defun tf-shape-resized-profile (shape pad-left pad-right pad-top pad-bottom amount width height
                                 / pad-x pad-y detail-padding amount-normalized kind
                                   half-width half-height inner-half-width inner-half-height
                                   base-half cloud-fit vertices points segments)
  (setq pad-left (max 0.0 pad-left)
        pad-right (max 0.0 pad-right)
        pad-top (max 0.0 pad-top)
        pad-bottom (max 0.0 pad-bottom)
        pad-x (* 0.5 (+ pad-left pad-right))
        pad-y (* 0.5 (+ pad-top pad-bottom))
        detail-padding (min pad-left pad-right pad-top pad-bottom)
        amount-normalized (/ (tf-clamp amount 0.0 100.0) 100.0)
        width (max width 1e-6)
        height (max height 1e-6)
        vertices nil
        points nil
        segments nil)
  (cond
    ((= shape 4)
     (setq kind "ELLIPSE"
           points (tf-ellipse-points-axes (* 0.5 width) (* 0.5 height))))
    ((= shape 5)
     (setq kind "CIRCLE"
           points (tf-circle-points-radius (* 0.25 (+ width height)))))
    (t
     (setq kind "POLYLINE"
           segments (if (= shape 7) 7 8))
     (cond
       ((= shape 7)
        (setq cloud-fit (tf-cloud-fit width height amount-normalized)
              vertices (tf-cloud-vertices-counts
                         (nth 0 cloud-fit) (nth 1 cloud-fit)
                         (nth 2 cloud-fit) (nth 3 cloud-fit))))
       ((= shape 8)
        (setq base-half (tf-callout-base-half width height amount-normalized)
              vertices (tf-callout-vertices (car base-half) (cadr base-half)
                                           detail-padding amount-normalized)))
       (t
        (setq half-width (* 0.5 width)
              half-height (* 0.5 height)
              inner-half-width (max 1e-6 (- half-width pad-x))
              inner-half-height (max 1e-6 (- half-height pad-y)))
        (cond
          ((= shape 1)
           (setq vertices (tf-rounded-vertices half-width half-height
                                               detail-padding amount-normalized)))
          ((= shape 2)
           (setq vertices (tf-points-to-vertices
                           (tf-shape-chamfered half-width half-height
                                               detail-padding amount-normalized))))
          ((= shape 3)
           (setq vertices (tf-rounded-vertices half-width half-height
                                               detail-padding 1.0)))
          ((= shape 6)
           (setq vertices (tf-points-to-vertices
                           (tf-shape-tag half-width half-height
                                         inner-half-width inner-half-height
                                         detail-padding amount-normalized))))
          (t
           (setq vertices (tf-points-to-vertices
                           (tf-shape-rectangle half-width half-height)))))))
     (setq points (tf-vertices-to-points vertices segments))))
  (list kind points vertices nil nil segments)
)

(defun tf-circle-geometry (points elevation / p0 p36 center radius)
  (if (>= (length points) 4)
    (progn
      (setq p0 (nth 0 points)
            p36 (nth (fix (/ (length points) 2.0)) points)
            center (list (/ (+ (car p0) (car p36)) 2.0)
                         (/ (+ (cadr p0) (cadr p36)) 2.0)
                         elevation)
            radius (/ (distance (list (car p0) (cadr p0))
                                (list (car p36) (cadr p36))) 2.0))
      (if (> radius 1e-9) (list center radius) nil))
    nil)
)

;;; Profile list: (kind points vertices ellipse circle segments)
;;;   kind      "POLYLINE", "ELLIPSE", or "CIRCLE"
;;;   points    dense world boundary (2D) used by fills, previews, and bounds
;;;   vertices  (x y bulge) list for LWPOLYLINE profiles
;;;   ellipse   (center major ratio) for ELLIPSE profiles
;;;   circle    (center radius) for CIRCLE profiles
;;;   segments  tessellation count per arc for fill/signature points
(defun tf-profile-points (profile)
  (nth 1 profile)
)

(defun tf-profile-valid-p (profile)
  (and profile (listp (nth 1 profile)) (> (length (nth 1 profile)) 2))
)

(defun tf-profile-translate (profile offset-x offset-y / kind points vertices ellipse circle segments
                                                                   result point vertex center major ratio)
  (if (null profile)
    nil
    (progn
      (setq kind (nth 0 profile)
            points (nth 1 profile)
            vertices (nth 2 profile)
            ellipse (nth 3 profile)
            circle (nth 4 profile)
            segments (nth 5 profile))
      (setq result nil)
      (foreach point points
        (setq result (cons (list (+ (car point) offset-x) (+ (cadr point) offset-y)) result)))
      (setq points (reverse result) result nil)
      (foreach vertex vertices
        (setq result (cons (list (+ (nth 0 vertex) offset-x)
                                 (+ (nth 1 vertex) offset-y)
                                 (nth 2 vertex)) result)))
      (setq vertices (reverse result))
      (if ellipse
        (progn
          (setq center (car ellipse) major (nth 1 ellipse) ratio (nth 2 ellipse))
          (setq ellipse
            (list (list (+ (car center) offset-x) (+ (cadr center) offset-y) (caddr center))
                  major ratio))))
      (if circle
        (progn
          (setq center (car circle))
          (setq circle
            (list (list (+ (car center) offset-x) (+ (cadr center) offset-y) (caddr center))
                  (cadr circle)))))
      (list kind points vertices ellipse circle segments)))
)

(defun tf-points-bounds (points / first min-x max-x min-y max-y point x y)
  (if points
    (progn
      (setq first t min-x 0.0 max-x 0.0 min-y 0.0 max-y 0.0)
      (foreach point points
        (setq x (car point) y (cadr point))
        (if first
          (setq min-x x max-x x min-y y max-y y first nil)
          (progn
            (if (< x min-x) (setq min-x x))
            (if (> x max-x) (setq max-x x))
            (if (< y min-y) (setq min-y y))
            (if (> y max-y) (setq max-y y)))))
      (list min-x max-x min-y max-y))
    nil
  )
)

;;; Bounds of a local profile using dense tessellation for bulged polylines
;;; so the outer extents of curved edges are measured accurately.
(defun tf-profile-geometry-bounds (profile / vertices points)
  (if profile
    (progn
      (setq vertices (nth 2 profile)
            points (nth 1 profile))
      (if vertices
        (tf-points-bounds (tf-vertices-to-points vertices 64))
        (tf-points-bounds points)))
    nil
  )
)

(defun tf-profile-align-bounds (profile min-x max-x min-y max-y
                                / bounds dx dy target-x target-y current-x current-y)
  (if profile
    (progn
      (setq bounds (tf-profile-geometry-bounds profile))
      (if bounds
        (progn
          (setq target-x (* 0.5 (+ min-x max-x))
                target-y (* 0.5 (+ min-y max-y))
                current-x (* 0.5 (+ (nth 0 bounds) (nth 1 bounds)))
                current-y (* 0.5 (+ (nth 2 bounds) (nth 3 bounds)))
                dx (- target-x current-x)
                dy (- target-y current-y))
          (if (or (> (abs dx) 1e-12) (> (abs dy) 1e-12))
            (setq profile (tf-profile-translate profile dx dy)))))))
  profile
)

;;; Manual resizing geometry helpers. Frame-local axes follow the same text
;;; rotation that was used to lay out the frame.
(defun tf-world-to-local-point (point center-x center-y rotation / dx dy c s)
  (setq dx (- (car point) center-x)
        dy (- (cadr point) center-y)
        c (cos rotation)
        s (sin rotation))
  (list (+ (* dx c) (* dy s))
        (- (* dy c) (* dx s)))
)

(defun tf-lwpolyline-vertices (data / vertices current item value)
  (setq vertices nil current nil)
  (foreach item data
    (setq value (cdr item))
    (cond
      ((= (car item) 10)
       (if current (setq vertices (cons current vertices)))
       (setq current (list (car value) (cadr value) 0.0)))
      ((= (car item) 42)
       (if current
         (setq current (list (nth 0 current) (nth 1 current) value))))))
  (if current (setq vertices (cons current vertices)))
  (reverse vertices)
)

(defun tf-ellipse-local-bounds (data center-x center-y rotation
                                / center major ratio local-center local-major
                                  mx my ex ey)
  (setq center (cdr (assoc 10 data))
        major (cdr (assoc 11 data))
        ratio (cdr (assoc 40 data))
        ratio (if (and (numberp ratio) (> ratio 1e-9)) ratio 1.0)
        local-center (tf-world-to-local-point center center-x center-y rotation)
        local-major
          (tf-world-to-local-point (list (car major) (cadr major))
                                   0.0 0.0 rotation)
        mx (car local-major)
        my (cadr local-major)
        ex (sqrt (+ (* mx mx) (* ratio ratio my my)))
        ey (sqrt (+ (* my my) (* ratio ratio mx mx))))
  (list (- (car local-center) ex) (+ (car local-center) ex)
        (- (cadr local-center) ey) (+ (cadr local-center) ey))
)

(defun tf-profile-local-bounds (profile target style
                                / rotation center-x center-y vertices points result
                                  vertex local point)
  (if profile
    (progn
      (setq rotation (if (= (nth 3 style) 1) (tf-normalize-angle (nth 4 target)) 0.0)
            center-x (nth 5 target)
            center-y (nth 6 target)
            vertices (nth 2 profile)
            points (nth 1 profile))
      (if vertices
        (progn
          (setq result nil)
          (foreach vertex vertices
            (setq local
              (tf-world-to-local-point
                (list (nth 0 vertex) (nth 1 vertex)) center-x center-y rotation))
            (setq result
              (cons (list (car local) (cadr local) (nth 2 vertex)) result)))
          (tf-points-bounds (tf-vertices-to-points (reverse result) 64)))
        (progn
          (setq result nil)
          (foreach point points
            (setq result
              (cons (tf-world-to-local-point point center-x center-y rotation) result)))
          (tf-points-bounds (reverse result)))))
    nil
  )
)

(defun tf-frame-local-bounds (entity target style
                              / data entity-type rotation center-x center-y
                                vertices result vertex point center radius)
  (setq data (if (and entity (not (tf-erased-p entity))) (entget entity) nil))
  (if data
    (progn
      (setq entity-type (cdr (assoc 0 data))
            rotation (if (= (nth 3 style) 1) (tf-normalize-angle (nth 4 target)) 0.0)
            center-x (nth 5 target)
            center-y (nth 6 target))
      (cond
        ((= entity-type "LWPOLYLINE")
         (setq vertices (tf-lwpolyline-vertices data)
               result nil)
         (foreach vertex vertices
           (setq point
             (tf-world-to-local-point
               (list (nth 0 vertex) (nth 1 vertex))
               center-x center-y rotation))
           (setq result
             (cons (list (car point) (cadr point) (nth 2 vertex)) result)))
         (if result
           (tf-points-bounds (tf-vertices-to-points (reverse result) 64))
           nil))
        ((= entity-type "ELLIPSE")
         (tf-ellipse-local-bounds data center-x center-y rotation))
        ((= entity-type "CIRCLE")
         (setq center
           (tf-world-to-local-point (cdr (assoc 10 data))
                                    center-x center-y rotation)
               radius (cdr (assoc 40 data)))
         (if (and center (numberp radius) (> radius 0.0))
           (list (- (car center) radius) (+ (car center) radius)
                 (- (cadr center) radius) (+ (cadr center) radius))
           nil))
        (t nil)))
    nil
  )
)

(defun tf-manual-deltas (base-bounds edited-bounds)
  (if (and base-bounds edited-bounds)
    (list
      (- (nth 0 base-bounds) (nth 0 edited-bounds))
      (- (nth 1 edited-bounds) (nth 1 base-bounds))
      (- (nth 3 edited-bounds) (nth 3 base-bounds))
      (- (nth 2 base-bounds) (nth 2 edited-bounds)))
    nil
  )
)

(defun tf-manual-tidy (deltas bounds / width height tolerance result value)
  (if (and deltas (listp deltas) (= (length deltas) 4) bounds)
    (progn
      (setq width (max 0.0 (- (nth 1 bounds) (nth 0 bounds)))
            height (max 0.0 (- (nth 3 bounds) (nth 2 bounds)))
            tolerance (max 1e-7 (* 1e-8 (max 1.0 width height)))
            result nil)
      (foreach value deltas
        (if (< (abs value) tolerance)
          (setq value 0.0)
          (setq value (atof (tf-num->str value))))
        (setq result (cons value result)))
      (setq result (reverse result))
      (if (and (= (nth 0 result) 0.0)
               (= (nth 1 result) 0.0)
               (= (nth 2 result) 0.0)
               (= (nth 3 result) 0.0))
        nil
        result))
    nil
  )
)

;;; Target list layout:
;;;   (content width height text-height rotation center-x center-y elevation)
;;; Style list layout:
;;;   (shape padding amount match-rotation color lineweight use-text-layer layer options)
(defun tf-layout-profile-manual (target style outer manual / world-width world-height local-width local-height
                          text-height padding gap rotation c s determinant solved
                          test-width test-height local-profile kind local-points local-vertices
                          segments elevation center-x center-y cos-r sin-r pad-list result
                          world-points world-vertices point vertex geometry base-bounds
                          min-x max-x min-y max-y desired-width desired-height)
  (setq world-width (nth 1 target)
        world-height (nth 2 target)
        local-width world-width
        local-height world-height
        rotation (if (= (nth 3 style) 1) (tf-normalize-angle (nth 4 target)) 0.0)
        c (abs (cos rotation))
        s (abs (sin rotation)))
  (if (= (nth 3 style) 1)
    (progn
      (setq determinant (- (* c c) (* s s)) solved nil)
      (if (> (abs determinant) 0.08)
        (progn
          (setq test-width (/ (- (* world-width c) (* world-height s)) determinant)
                test-height (/ (- (* world-height c) (* world-width s)) determinant))
          (if (and (> test-width 0.0) (> test-height 0.0))
            (setq local-width test-width
                  local-height test-height
                  solved t))
        )
      )
      (if (not solved)
        (setq local-width (+ (* world-width c) (* world-height s))
              local-height (+ (* world-width s) (* world-height c)))
      )
    )
  )
  ;; Flat geometry such as a line has one zero dimension; give it a thin
  ;; visible body so shapes with no padding still produce a valid frame.
  (if (<= local-width 1e-9)
    (setq local-width (max world-width (max (* local-height 0.05) 0.1))))
  (if (<= local-height 1e-9)
    (setq local-height (max world-height (max (* local-width 0.05) 0.1))))
  (setq text-height (nth 3 target))
  (if (<= text-height 1e-9)
    (setq text-height (max local-height (max (* local-width 0.25) 0.1)))
  )
  (setq padding (tf-style-padding style text-height)
        gap (if outer (tf-style-gap style text-height) 0.0)
        pad-list (list (+ (nth 0 padding) gap)
                       (+ (nth 1 padding) gap)
                       (+ (nth 2 padding) gap)
                       (+ (nth 3 padding) gap)))
  (setq local-profile
    (tf-shape-local-profile (nth 0 style) local-width local-height
                            (nth 0 pad-list) (nth 1 pad-list)
                            (nth 2 pad-list) (nth 3 pad-list)
                            (nth 2 style)))
  ;; A manual resize stores how far each side was expanded from the
  ;; auto-fitted frame. Rebuild the canonical shape at the expanded bounds
  ;; so text edits keep the manual size without distorting curved shapes.
  (if manual
    (progn
      (setq base-bounds (tf-profile-geometry-bounds local-profile))
      (if (and base-bounds (listp manual) (= (length manual) 4))
        (progn
          (setq min-x (- (nth 0 base-bounds) (nth 0 manual))
                max-x (+ (nth 1 base-bounds) (nth 1 manual))
                min-y (- (nth 2 base-bounds) (nth 3 manual))
                max-y (+ (nth 3 base-bounds) (nth 2 manual))
                desired-width (max 1e-6 (- max-x min-x))
                desired-height (max 1e-6 (- max-y min-y))
                local-profile
                  (tf-shape-resized-profile (nth 0 style)
                                            (nth 0 pad-list) (nth 1 pad-list)
                                            (nth 2 pad-list) (nth 3 pad-list)
                                            (nth 2 style)
                                            desired-width desired-height)
                local-profile
                  (tf-profile-align-bounds local-profile min-x max-x min-y max-y)))))
  )
  (setq kind (nth 0 local-profile)
        local-points (nth 1 local-profile)
        local-vertices (nth 2 local-profile)
        segments (nth 5 local-profile)
        elevation (nth 7 target)
        center-x (nth 5 target)
        center-y (nth 6 target)
        cos-r (cos rotation)
        sin-r (sin rotation))
  (setq world-points nil)
  (foreach point local-points
    (setq world-points
      (cons
        (list (+ (- (* (car point) cos-r) (* (cadr point) sin-r)) center-x)
              (+ (+ (* (car point) sin-r) (* (cadr point) cos-r)) center-y))
        world-points)))
  (setq world-points (reverse world-points))
  (setq world-vertices nil)
  (foreach vertex local-vertices
    (setq world-vertices
      (cons
        (list (+ (- (* (nth 0 vertex) cos-r) (* (nth 1 vertex) sin-r)) center-x)
              (+ (+ (* (nth 0 vertex) sin-r) (* (nth 1 vertex) cos-r)) center-y)
              (nth 2 vertex))
        world-vertices)))
  (setq world-vertices (reverse world-vertices))
  (cond
    ((= kind "ELLIPSE")
     (setq geometry (tf-ellipse-geometry world-points elevation)))
    ((= kind "CIRCLE")
     (setq geometry (tf-circle-geometry world-points elevation)))
  )
  (list kind world-points world-vertices
        (if (= kind "ELLIPSE") geometry nil)
        (if (= kind "CIRCLE") geometry nil)
        segments)
)

(defun tf-layout-profile (target style outer)
  (tf-layout-profile-manual target style outer nil)
)

(defun tf-layout-points (target style outer)
  (nth 1 (tf-layout-profile target style outer))
)

(defun tf-layout (target style)
  (tf-layout-points target style nil)
)

(defun tf-layout-outer (target style)
  (tf-layout-points target style t)
)

(defun tf-layout-outer-profile (target style)
  (tf-layout-profile target style t)
)

(defun tf-translate-points (points offset-x offset-y / result point)
  (setq result nil)
  (foreach point points
    (setq result
      (cons (list (+ (car point) offset-x) (+ (cadr point) offset-y)) result)))
  (reverse result)
)

;;; ---------------------------------------------------------------------------
;;; XData and link codec (compatible with the .NET Encase)
;;; ---------------------------------------------------------------------------
(defun tf-ensure-regapp (name)
  (if (not (tblsearch "APPID" name))
    (vl-catch-all-apply 'regapp (list name))
  )
  t
)

;; entmod reliably writes XData on simple entities, but complex objects such as
;; ACAD_TABLE and MULTILEADER may ignore it. These ActiveX helpers provide the
;; fallback that lets extended framing link those objects.
(defun tf-vla-object (entity / object)
  (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
  (if (vl-catch-all-error-p object) nil object)
)

(defun tf-variant-value (value / unwrapped)
  (if (= (type value) 'variant)
    (progn
      (setq unwrapped (vl-catch-all-apply 'vlax-variant-value (list value)))
      (if (vl-catch-all-error-p unwrapped) nil unwrapped))
    value)
)

(defun tf-vla-read-xdata-strings (entity app / object types values call-result
                                  type-list value-list result index item value)
  (setq object (tf-vla-object entity))
  (if object
    (progn
      (setq types nil values nil)
      (setq call-result
        (vl-catch-all-apply 'vla-getxdata (list object app 'types 'values)))
      (if (or (vl-catch-all-error-p call-result) (null call-result))
        nil
        (progn
          (setq type-list
            (if types
              (vl-catch-all-apply 'vlax-safearray->list (list types))
              nil))
          (setq value-list
            (if values
              (vl-catch-all-apply 'vlax-safearray->list (list values))
              nil))
          (if (and type-list value-list
                   (not (vl-catch-all-error-p type-list))
                   (not (vl-catch-all-error-p value-list)))
            (progn
              (setq result nil index 0)
              (foreach item value-list
                (if (and (< index (length type-list))
                         (= (nth index type-list) 1000))
                  (progn
                    (setq value (tf-variant-value item))
                    (if (tf-text-p value)
                      (setq result (cons value result)))))
                (setq index (1+ index)))
              (setq result (reverse result)))
            (setq result nil)))))
  )
  result
)

(defun tf-vla-setxdata-variant (object type-array value-array)
  (vla-setxdata object
                (vlax-make-variant type-array)
                (vlax-make-variant value-array))
)

(defun tf-vla-set-xdata-strings (entity app values / object count type-array
                                 value-array index result)
  (setq object (tf-vla-object entity))
  (if object
    (progn
      (setq count (length values))
      ;; Element 0 is the registered application name (type 1001); the
      ;; remaining elements carry the 1000 strings in their original order.
      (setq type-array (vlax-make-safearray vlax-vbinteger (cons 0 count)))
      (setq value-array (vlax-make-safearray vlax-vbvariant (cons 0 count)))
      (vlax-safearray-put-element type-array 0 1001)
      (vlax-safearray-put-element value-array 0 app)
      (setq index 1)
      (foreach value values
        (vlax-safearray-put-element type-array index 1000)
        (vlax-safearray-put-element value-array index value)
        (setq index (1+ index)))
      (setq result
        (vl-catch-all-apply 'vla-setxdata
          (list object type-array value-array)))
      (if (and (not (vl-catch-all-error-p result))
               (equal (tf-vla-read-xdata-strings entity app) values))
        t
        (progn
          ;; Hosts differ in whether input variants are wrapped automatically.
          (setq result
            (vl-catch-all-apply 'tf-vla-setxdata-variant
              (list object type-array value-array)))
          (if (vl-catch-all-error-p result)
            nil
            (equal (tf-vla-read-xdata-strings entity app) values))))))
)

(defun tf-complex-entity-p (entity / data)
  (setq data (vl-catch-all-apply 'entget (list entity)))
  (and data
       (not (vl-catch-all-error-p data))
       (member (cdr (assoc 0 data)) '("ACAD_TABLE" "MULTILEADER")))
)

(defun tf-read-xdata-string (entity app)
  (car (tf-read-xdata-strings entity app))
)

(defun tf-read-xdata-strings (entity app / data pair-list pair result item)
  (setq result nil)
  (setq data (vl-catch-all-apply 'entget (list entity (list app))))
  (if (or (vl-catch-all-error-p data) (null data))
    (setq result (tf-vla-read-xdata-strings entity app))
    (progn
      (setq pair-list (cdr (assoc -3 data)))
      (setq pair (assoc app pair-list))
      (if pair
        (foreach item (cdr pair)
          (if (= (car item) 1000)
            (setq result (cons (cdr item) result)))))
      (setq result (reverse result))
      ;; A few hosts do not expose complex-object XData through entget.
      (if (and (null result) (tf-complex-entity-p entity))
        (setq result (tf-vla-read-xdata-strings entity app))))
  )
  result
)

(defun tf-set-xdata-strings (entity app values / data xdata others pair result)
  (tf-ensure-regapp app)
  (setq data (entget entity))
  (if data
    (progn
      (setq xdata (cdr (assoc -3 data)) others nil)
      (foreach pair xdata
        (if (/= (strcase (car pair)) (strcase app))
          (setq others (append others (list pair)))
        )
      )
      (if values
        (setq others
          (append others
            (list
              (cons app
                (mapcar '(lambda (value) (cons 1000 value)) values)))))
        (setq others (append others (list (list app))))
      )
      (if (assoc -3 data)
        (setq data (vl-remove (assoc -3 data) data))
      )
      (setq data (append data (list (cons -3 others))))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (if (and (not (vl-catch-all-error-p result))
               result
               (equal (tf-read-xdata-strings entity app) values))
        t
        ;; Complex entities such as tables and multileaders may accept the
        ;; entity list but silently ignore the XData; retry through ActiveX.
        (tf-vla-set-xdata-strings entity app values)))
    (tf-vla-set-xdata-strings entity app values))
)

(defun tf-aux-decode (strings / result text position key value)
  (setq result nil)
  (foreach text strings
    (setq position (vl-string-search "=" text))
    (if position
      (progn
        (setq key (strcase (tf-trim (substr text 1 position))))
        (setq value (tf-trim (substr text (+ position 2))))
        (if (and (/= key "") (/= value ""))
          (setq result (cons (cons key value) result))))))
  (reverse result)
)

(defun tf-read-aux (entity)
  (tf-aux-decode (tf-read-xdata-strings entity *tf-aux-app*))
)

(defun tf-aux-get (aux key / pair)
  (setq pair (assoc key aux))
  (if pair (cdr pair) nil)
)

(defun tf-aux-set (aux key value)
  (tf-alist-set key value aux)
)

(defun tf-aux-strings (aux / result pair)
  (setq result nil)
  (foreach pair aux
    (if (cdr pair)
      (setq result (cons (strcat (car pair) "=" (cdr pair)) result))))
  (reverse result)
)

(defun tf-write-aux (entity aux)
  (tf-set-xdata-strings entity *tf-aux-app* (tf-aux-strings aux))
)

;;; Manual frame resizing override: left, right, top, bottom expansion
;;; deltas in the frame's local axes, stored relative to the auto-fitted base.
(defun tf-manual-decode (aux / raw parts values valid part)
  (setq raw (tf-aux-get aux "MANUAL"))
  (if (tf-text-p raw)
    (progn
      (setq parts (tf-split raw 44) valid t)
      (if (= (length parts) 4)
        (progn
          (foreach part parts
            (if (= (tf-trim part) "") (setq valid nil)))
          (if valid (setq values (mapcar 'atof parts))))
        (setq valid nil))
      (if valid values nil))
    nil
  )
)

(defun tf-manual-encode (deltas / parts)
  (if (and deltas (listp deltas) (= (length deltas) 4))
    (progn
      (setq parts (mapcar 'tf-num->str deltas))
      (if (and (= (nth 0 parts) "0")
               (= (nth 1 parts) "0")
               (= (nth 2 parts) "0")
               (= (nth 3 parts) "0"))
        nil
        (tf-join parts ",")))
    nil
  )
)

(defun tf-manual-clear (entity / aux saved-busy)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (setq aux (tf-read-aux entity))
      (if (tf-aux-get aux "MANUAL")
        (progn
          (setq saved-busy *tf-busy* *tf-busy* t)
          (tf-write-aux entity (tf-aux-set aux "MANUAL" nil))
          (setq *tf-busy* saved-busy)
          t)
        nil))
    nil
  )
)

(defun tf-set-xdata (entity app value)
  (tf-set-xdata-strings entity app (if (tf-text-p value) (list value) nil))
)

(defun tf-clear-xdata (entity app)
  ;; An application named with no data in the -3 group removes that
  ;; application's XData. Other applications are preserved.
  (tf-set-xdata-strings entity app nil)
)

(defun tf-layer-sanitize (name / characters)
  (setq name (tf-trim (if (tf-text-p name) name "TEXT-FRAME")))
  (setq characters (vl-remove-if '(lambda (code) (< code 32)) (vl-string->list name)))
  (setq name (vl-list->string characters))
  (setq name (vl-string-translate "<>/\\\":;?*|,=" "------------" name))
  (setq name (tf-trim name))
  (if (= name "") (setq name "TEXT-FRAME"))
  (if (> (strlen name) *tf-max-layer*)
    (setq name (tf-trim (substr name 1 *tf-max-layer*)))
  )
  name
)

(defun tf-dxf-set (data code value / pair)
  (setq pair (assoc code data))
  (if pair
    (subst (cons code value) pair data)
    (append data (list (cons code value))))
)

(defun tf-dxf-remove (data code)
  (vl-remove-if '(lambda (pair) (= (car pair) code)) data)
)

(defun tf-ensure-layer (name locked / record data result)
  (setq name (tf-layer-sanitize name))
  (setq record (tblsearch "LAYER" name))
  (if (null record)
    (vl-catch-all-apply 'entmake
      (list
        (list
          '(0 . "LAYER")
          '(100 . "AcDbSymbolTableRecord")
          '(100 . "AcDbLayerTableRecord")
          (cons 2 name)
          (cons 70 (if locked 4 0))
          '(62 . 7)
          '(6 . "Continuous"))))
    (if locked
      (progn
        (setq data (entget (tblobjname "LAYER" name)))
        (if (and data (/= 4 (logand 4 (cdr (assoc 70 data)))))
          (progn
            (setq data (subst (cons 70 (+ 4 (cdr (assoc 70 data))))
                              (assoc 70 data) data))
            (setq result (vl-catch-all-apply 'entmod (list data)))
            (if (vl-catch-all-error-p result) nil t)))))
  )
  name
)

(defun tf-resolve-linetype (name / document result)
  (setq name (tf-trim (if (tf-text-p name) name "ByLayer")))
  (if (or (= name "") (equal (strcase name) "BYLAYER")
          (equal (strcase name) "BYBLOCK")
          (tblsearch "LTYPE" name))
    name
    (progn
      (setq document (vl-catch-all-apply 'vla-get-ActiveDocument
                       (list (vlax-get-acad-object))))
      (if (not (vl-catch-all-error-p document))
        (progn
          (setq result
            (vl-catch-all-apply 'vla-Load
              (list (vla-get-Linetypes document) name)))))
      (if (and (not (vl-catch-all-error-p result))
               (tblsearch "LTYPE" name))
        name
        "Continuous")))
)

(defun tf-apply-entity-attrs (entity style / data color tc trans lt lts)
  (setq data (entget entity))
  (if data
    (progn
      (setq color (nth 4 style)
            tc (tf-opt style "TC")
            trans (tf-opt style "TRANS")
            lt (tf-opt style "LT")
            lts (tf-opt style "LTS"))
      (if (>= tc 0)
        (progn
          (setq data (tf-dxf-set data 62 256))
          (setq data (tf-dxf-set data 420 tc)))
        (progn
          (setq data (tf-dxf-set data 62 color))
          (setq data (tf-dxf-remove data 420))))
      (setq data (tf-dxf-set data 370 (tf-dxf-lineweight (nth 5 style))))
      (if (or (null lt) (= lt "") (equal (strcase lt) "BYLAYER"))
        (setq data (tf-dxf-remove data 6))
        (setq data (tf-dxf-set data 6 (tf-resolve-linetype lt))))
      (setq data (tf-dxf-set data 48 (if (numberp lts) lts 1.0)))
      (if (>= trans 0)
        (setq data (tf-dxf-set data 440 trans))
        (setq data (tf-dxf-remove data 440)))
      (setq data (tf-dxf-set data 60 (if *tf-frames-hidden* 1 0)))
      (entmod data)
    )
    nil
  )
)

(defun tf-resolve-layer (entity-data style / name)
  (cond
    ((= (tf-opt style "LOCK") 1)
     (tf-ensure-layer *tf-lock-layer* t))
    ((= (nth 6 style) 1)
     (cdr (assoc 8 entity-data)))
    (t
     (setq name (tf-layer-sanitize (nth 7 style)))
     (tf-ensure-layer name nil)
     name)
  )
)

(defun tf-layer-locked-p (name / record)
  (if (tf-text-p name)
    (progn
      (setq record (tblsearch "LAYER" name))
      (and record (= 4 (logand 4 (cdr (assoc 70 record))))))
    nil)
)

;;; Temporarily clear or restore the locked bit on the frame layer. Locked
;;; layers reject entmod/entdel, but the stored lock flag is still wanted so
;;; users cannot accidentally edit frames through the UI.
(defun tf-set-layer-locked (name locked / data flags record)
  (if (tf-text-p name)
    (progn
      (setq record (tblsearch "LAYER" name))
      (if record
        (progn
          (setq data (entget (tblobjname "LAYER" name)))
          (if data
            (progn
              (setq flags (cdr (assoc 70 data)))
              (setq flags
                (if locked
                  (logior flags 4)
                  (logand flags (~ 4))))
              (if (/= flags (cdr (assoc 70 data)))
                (progn
                  (setq data (subst (cons 70 flags) (assoc 70 data) data))
                  (vl-catch-all-apply 'entmod (list data)))))))))
  )
  record
)

(defun tf-unlock-frame-layer (layer)
  (if (tf-layer-locked-p layer)
    (progn (tf-set-layer-locked layer nil) t)
    nil)
)

(defun tf-link-encode (frame-handle style / layer)
  (setq style (tf-style-normalize style))
  (setq layer (nth 7 style))
  (if (not (tf-text-p layer)) (setq layer "TEXT-FRAME"))
  (setq layer (vl-string-translate "|\r\n" "___" layer))
  (strcat
    "T1|"
    (if (tf-text-p frame-handle) frame-handle "")
    "|" (itoa (nth 0 style))
    "|" (tf-num->str (nth 1 style))
    "|" (tf-num->str (nth 2 style))
    "|" (itoa (nth 3 style))
    "|" (itoa (nth 4 style))
    "|" (tf-num->str (nth 5 style))
    "|" (itoa (nth 6 style))
    "|" layer)
)

(defun tf-link-parse (data / parts shape)
  (if (tf-text-p data)
    (progn
      (setq parts (tf-split data 124))
      (if (and (>= (length parts) 10) (= (nth 0 parts) "T1"))
        (progn
          (setq shape (atoi (nth 2 parts)))
          (if (and (>= shape 0) (<= shape 8))
            (list
              (nth 1 parts)
              (tf-style-normalize
                (list
                  shape
                  (atof (nth 3 parts))
                  (atof (nth 4 parts))
                  (if (= (nth 5 parts) "0") 0 1)
                  (atoi (nth 6 parts))
                  (atof (nth 7 parts))
                  (if (= (nth 8 parts) "0") 0 1)
                  (nth 9 parts))))
            nil))
        nil
      )
    )
    nil
  )
)

(defun tf-read-style (entity / link options)
  (setq link (tf-link-parse (tf-read-xdata-string entity *tf-text-app*)))
  (if link
    (progn
      (setq options
        (tf-options-decode-list
          (tf-read-xdata-strings entity *tf-opts-app*)))
      (list (car link) (tf-style-with-options (nth 1 link) options)))
    nil)
)

(defun tf-write-style-options (entity style)
  (tf-set-xdata-strings entity *tf-opts-app* (tf-options-strings style))
)

(defun tf-erased-p (entity / object result)
  (if (null entity)
    t
    (progn
      (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
      (if (vl-catch-all-error-p object)
        t
        (progn
          (setq result (vl-catch-all-apply 'vlax-erased-p (list object)))
          (if (vl-catch-all-error-p result)
            ;; Fallback for hosts without vlax-erased-p.
            (progn
              (setq result (vl-catch-all-apply 'entget (list entity)))
              (if (vl-catch-all-error-p result) t (not result)))
            result)))))
)

(defun tf-owned-by (frame owner / data actual)
  (if (and frame
           owner
           (not (tf-erased-p frame))
           (setq data (entget frame)))
    (and
      (member (cdr (assoc 0 data)) '("LWPOLYLINE" "ELLIPSE" "CIRCLE"))
      (setq actual (tf-read-xdata-string frame *tf-frame-app*))
      (equal (strcase actual) (strcase owner)))
    nil
  )
)

(defun tf-owned-entity-by (entity owner / data actual)
  (if (and entity
           owner
           (not (tf-erased-p entity))
           (setq data (entget entity)))
    (progn
      (setq actual (tf-read-xdata-string entity *tf-frame-app*))
      (equal (strcase actual) (strcase owner)))
    nil)
)

(defun tf-owned-frame (frame text-handle)
  (tf-owned-by frame (if text-handle (strcat "F1|" text-handle) nil))
)

(defun tf-poly-vertex-count (frame / data)
  (if (and frame (not (tf-erased-p frame)) (setq data (entget frame)))
    (if (= (cdr (assoc 0 data)) "LWPOLYLINE")
      (cdr (assoc 90 data))
      nil)
    nil
  )
)

(defun tf-frame-entity-type (frame / data)
  (if (and frame (not (tf-erased-p frame)) (setq data (entget frame)))
    (cdr (assoc 0 data))
    nil)
)

(defun tf-dxf-lineweight (lineweight / value candidates best best-distance distance)
  (if (or (not (numberp lineweight)) (<= lineweight 0.0))
    -1
    (progn
      ;; Group 370 accepts only these values (hundredths of a millimetre).
      ;; .NET links may carry any value, so snap to the nearest valid one.
      (setq candidates
        '(0 5 9 13 15 18 20 25 30 35 40 50 53 60 70 80 90 100 106 120 140 158 200 211))
      (setq value (fix (+ 0.5 (* lineweight 100.0))))
      (setq best (car candidates) best-distance (abs (- value best)))
      (foreach candidate (cdr candidates)
        (setq distance (abs (- value candidate)))
        (if (< distance best-distance)
          (setq best candidate best-distance distance)))
      best))
)

;;; ---------------------------------------------------------------------------
;;; Text target extents
;;; ---------------------------------------------------------------------------
(defun tf-read-target (entity entity-data / object minimum maximum minimum-list maximum-list
                        width height rotation direction content text-height entity-type
                        structured)
  (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
  (if (or (vl-catch-all-error-p object)
          (vl-catch-all-error-p
            (vl-catch-all-apply 'vla-getboundingbox
              (list object 'minimum 'maximum))))
    nil
    (progn
      (setq minimum-list (vlax-safearray->list minimum)
            maximum-list (vlax-safearray->list maximum)
            width (- (car maximum-list) (car minimum-list))
            height (- (cadr maximum-list) (cadr minimum-list))
            entity-type (cdr (assoc 0 entity-data))
            ;; Text-like targets need a real two-dimensional box. Arbitrary
            ;; geometry such as horizontal lines may be flat in one direction.
            structured
              (member entity-type
                '("TEXT" "MTEXT" "ATTRIB" "ATTDEF"
                  "ACAD_TABLE" "MULTILEADER" "INSERT")))
      (if (if structured
            (or (<= width 1e-9) (<= height 1e-9))
            (and (<= width 1e-9) (<= height 1e-9)))
        nil
        (progn
          (if structured
            (progn
              (setq rotation (cdr (assoc 50 entity-data)))
              (if (null rotation)
                (progn
                  ;; Group 11 is an X-axis direction vector only for MTEXT.
                  ;; For TEXT it is the optional justification alignment point,
                  ;; so a zero-rotation justified TEXT must stay at 0.0.
                  (if (= entity-type "MTEXT")
                    (progn
                      (setq direction (cdr (assoc 11 entity-data)))
                      (if (and direction (not (equal direction '(0.0 0.0 0.0))))
                        (setq rotation (atan (cadr direction) (car direction)))
                        (setq rotation 0.0)))
                    (setq rotation 0.0)))
              )
              (setq content (cdr (assoc 1 entity-data)))
              (if (not (tf-text-p content)) (setq content entity-type))
              (setq text-height (cdr (assoc 40 entity-data)))
              (if (not (numberp text-height)) (setq text-height 0.0)))
            (setq rotation 0.0
                  content entity-type
                  text-height 0.0))
          (list
            content
            width
            height
            text-height
            rotation
            (/ (+ (car minimum-list) (car maximum-list)) 2.0)
            (/ (+ (cadr minimum-list) (cadr maximum-list)) 2.0)
            (caddr minimum-list))))))
)

;;; ---------------------------------------------------------------------------
;;; Frame entity creation and updates
;;; ---------------------------------------------------------------------------
(defun tf-erase-frame (frame / result data layer was-locked)
  (if (and frame (not (tf-erased-p frame)))
    (progn
      (setq data (entget frame))
      (setq layer (if data (cdr (assoc 8 data)) nil))
      (setq was-locked (tf-unlock-frame-layer layer))
      (vl-catch-all-apply 'tf-detach-frame-reactor (list frame))
      (setq result (vl-catch-all-apply 'entdel (list frame)))
      (if was-locked (tf-set-layer-locked layer t))
      ;; Do not trust entdel's return value; ask the object itself.
      (if (vl-catch-all-error-p result) nil (tf-erased-p frame)))
    nil
  )
)

(defun tf-points-array (points / array index)
  (setq array
    (vlax-make-safearray
      vlax-vbDouble
      (cons 0 (1- (* 2 (length points))))))
  (setq index 0)
  (foreach point points
    (vlax-safearray-put-element array index (car point))
    (vlax-safearray-put-element array (1+ index) (cadr point))
    (setq index (+ index 2))
  )
  array
)

(defun tf-ellipse-geometry (points elevation
                            / count p0 p18 p36 center axis-a axis-b a b)
  (setq count (length points))
  (if (>= count 72)
    (progn
      (setq p0 (nth 0 points)
            p18 (nth 18 points)
            p36 (nth 36 points)
            center (list (/ (+ (car p0) (car p36)) 2.0)
                         (/ (+ (cadr p0) (cadr p36)) 2.0)
                         elevation)
            axis-a (list (- (car p0) (car center))
                         (- (cadr p0) (cadr center)))
            axis-b (list (- (car p18) (car center))
                         (- (cadr p18) (cadr center)))
            a (distance (list (car center) (cadr center)) p0)
            b (distance (list (car center) (cadr center)) p18))
      (if (and (> a 1e-9) (> b 1e-9))
        (if (>= a b)
          (list center
                (list (car axis-a) (cadr axis-a) 0.0)
                (/ b a))
          (list center
                (list (car axis-b) (cadr axis-b) 0.0)
                (/ a b)))
        nil))
    nil)
)

(defun tf-ellipse-entmake-data (geometry layer style
                                / center major ratio tc trans lt lts)
  (setq center (nth 0 geometry)
        major (nth 1 geometry)
        ratio (nth 2 geometry)
        tc (tf-opt style "TC")
        trans (tf-opt style "TRANS")
        lt (tf-opt style "LT")
        lts (tf-opt style "LTS"))
  (append
    (list
      '(0 . "ELLIPSE")
      '(100 . "AcDbEntity")
      (cons 8 layer)
      (cons 62 (if (>= tc 0) 256 (nth 4 style)))
      (cons 370 (tf-dxf-lineweight (nth 5 style)))
      (cons 48 (if (numberp lts) lts 1.0))
      '(100 . "AcDbEllipse")
      (cons 10 center)
      (cons 11 major)
      '(210 0.0 0.0 1.0)
      (cons 40 (min 1.0 (max 1e-6 ratio)))
      '(41 . 0.0)
      (cons 42 *tf-2pi*))
    (if (and lt (/= lt "") (not (equal (strcase lt) "BYLAYER")))
      (list (cons 6 (tf-resolve-linetype lt))))
    (if (>= tc 0) (list (cons 420 tc)))
    (if (>= trans 0) (list (cons 440 trans)))
    (if *tf-frames-hidden* (list (cons 60 1))))
)

(defun tf-entmake-entity (data / entity result)
  (setq entity (vl-catch-all-apply 'entmakex (list data)))
  (if (vl-catch-all-error-p entity) (setq entity nil))
  (if (null entity)
    (progn
      ;; entmakex is missing in a few hosts. entmake returns the definition
      ;; data rather than the entity name, so take the new last entity.
      (setq result (vl-catch-all-apply 'entmake (list data)))
      (if (or (vl-catch-all-error-p result) (null result))
        (setq entity nil)
        (setq entity (entlast)))))
  entity
)

(defun tf-create-polyline-frame (vertices layer style elevation owner space allow-entmake
                                 / data entity object ename tc trans lt lts index vertex
                                   points bulge result ok)
  (setq tc (tf-opt style "TC")
        trans (tf-opt style "TRANS")
        lt (tf-opt style "LT")
        lts (tf-opt style "LTS"))
  (setq points nil)
  (foreach vertex vertices
    (setq points (cons (list (nth 0 vertex) (nth 1 vertex)) points)))
  (setq points (reverse points))
  (setq data
    (append
      (list
        '(0 . "LWPOLYLINE")
        '(100 . "AcDbEntity")
        (cons 8 layer)
        (cons 62 (if (>= tc 0) 256 (nth 4 style)))
        (cons 370 (tf-dxf-lineweight (nth 5 style)))
        (cons 48 (if (numberp lts) lts 1.0))
        '(100 . "AcDbPolyline")
        (cons 90 (length vertices))
        '(70 . 1)
        (cons 38 elevation))
      (if (and lt (/= lt "") (not (equal (strcase lt) "BYLAYER")))
        (list (cons 6 (tf-resolve-linetype lt))))
      (if (>= tc 0) (list (cons 420 tc)))
      (if (>= trans 0) (list (cons 440 trans)))
      (if *tf-frames-hidden* (list (cons 60 1)))))
  (foreach vertex vertices
    (setq data (append data (list (cons 10 (list (nth 0 vertex) (nth 1 vertex))))))
    (setq bulge (nth 2 vertex))
    (if (and (numberp bulge) (> (abs bulge) 1e-12))
      (setq data (append data (list (cons 42 bulge))))))
  (setq data (append data (list '(210 0.0 0.0 1.0))))
  ;; Prefer the ActiveX space object. It can create a frame in a layout that
  ;; is not the current editing space, which entmake cannot do.
  (if space
    (progn
      (setq object
        (vl-catch-all-apply 'vla-AddLightWeightPolyline
          (list space (tf-points-array points))))
      (if (not (vl-catch-all-error-p object))
        (progn
          (vl-catch-all-apply 'vla-put-Closed (list object :vlax-true))
          (vl-catch-all-apply 'vla-put-Elevation (list object elevation))
          (vl-catch-all-apply 'vla-put-Layer (list object layer))
          (setq index 0 ok t)
          (foreach vertex vertices
            (setq bulge (nth 2 vertex))
            (if (and (numberp bulge) (> (abs bulge) 1e-12))
              (progn
                (setq result
                  (vl-catch-all-apply 'vla-SetBulge (list object index bulge)))
                (if (vl-catch-all-error-p result) (setq ok nil))))
            (setq index (1+ index)))
          (if ok
            (progn
              (setq ename
                (vl-catch-all-apply 'vlax-vla-object->ename (list object)))
              (if (not (vl-catch-all-error-p ename))
                (setq entity ename)))
            (progn
              ;; Do not leave a half-configured polyline when bulge support
              ;; is unavailable in the ActiveX wrapper.
              (vl-catch-all-apply 'vla-Delete (list object))))))))
  (if (and (null entity) allow-entmake)
    (setq entity (tf-entmake-entity data)))
  (if entity
    (progn
      (tf-apply-entity-attrs entity style)
      (if (tf-set-xdata entity *tf-frame-app* owner)
        entity
        (progn
          (tf-erase-frame entity)
          nil)))
    nil
  )
)

(defun tf-create-ellipse-frame (geometry layer style elevation owner space allow-entmake
                                / data entity object ename center major ratio)
  (if (null geometry)
    nil
    (progn
      (setq center (nth 0 geometry)
            major (nth 1 geometry)
            ratio (nth 2 geometry))
      ;; Prefer ActiveX so frames can be created in a layout that is not current.
      (if space
        (progn
          (setq object
            (vl-catch-all-apply 'vla-AddEllipse
              (list space
                    (vlax-3d-point center)
                    (vlax-3d-point major)
                    (min 1.0 (max 1e-6 ratio)))))
          (if (not (vl-catch-all-error-p object))
            (progn
              (vl-catch-all-apply 'vla-put-Layer (list object layer))
              (setq ename
                (vl-catch-all-apply 'vlax-vla-object->ename (list object)))
              (if (not (vl-catch-all-error-p ename))
                (setq entity ename))))))
      (if (and (null entity) allow-entmake)
        (progn
          (setq data (tf-ellipse-entmake-data geometry layer style))
          (setq entity (tf-entmake-entity data))))
      (if entity
        (progn
          (tf-apply-entity-attrs entity style)
          (if (tf-set-xdata entity *tf-frame-app* owner)
            entity
            (progn
              (tf-erase-frame entity)
              nil)))
        nil))
  )
)

(defun tf-circle-entmake-data (geometry layer style
                               / center radius tc trans lt lts)
  (setq center (nth 0 geometry)
        radius (nth 1 geometry)
        tc (tf-opt style "TC")
        trans (tf-opt style "TRANS")
        lt (tf-opt style "LT")
        lts (tf-opt style "LTS"))
  (append
    (list
      '(0 . "CIRCLE")
      '(100 . "AcDbEntity")
      (cons 8 layer)
      (cons 62 (if (>= tc 0) 256 (nth 4 style)))
      (cons 370 (tf-dxf-lineweight (nth 5 style)))
      (cons 48 (if (numberp lts) lts 1.0))
      '(100 . "AcDbCircle")
      (cons 10 center)
      (cons 40 radius)
      '(210 0.0 0.0 1.0))
    (if (and lt (/= lt "") (not (equal (strcase lt) "BYLAYER")))
      (list (cons 6 (tf-resolve-linetype lt))))
    (if (>= tc 0) (list (cons 420 tc)))
    (if (>= trans 0) (list (cons 440 trans)))
    (if *tf-frames-hidden* (list (cons 60 1))))
)

(defun tf-create-circle-frame (geometry layer style elevation owner space allow-entmake
                               / data entity object ename center radius)
  (if (null geometry)
    nil
    (progn
      (setq center (nth 0 geometry)
            radius (nth 1 geometry))
      (if space
        (progn
          (setq object
            (vl-catch-all-apply 'vla-AddCircle
              (list space (vlax-3d-point center) radius)))
          (if (not (vl-catch-all-error-p object))
            (progn
              (vl-catch-all-apply 'vla-put-Layer (list object layer))
              (setq ename
                (vl-catch-all-apply 'vlax-vla-object->ename (list object)))
              (if (not (vl-catch-all-error-p ename))
                (setq entity ename))))))
      (if (and (null entity) allow-entmake)
        (progn
          (setq data (tf-circle-entmake-data geometry layer style))
          (setq entity (tf-entmake-entity data))))
      (if entity
        (progn
          (tf-apply-entity-attrs entity style)
          (if (tf-set-xdata entity *tf-frame-app* owner)
            entity
            (progn
              (tf-erase-frame entity)
              nil)))
        nil))
  )
)

(defun tf-create-frame (profile layer style elevation owner space allow-entmake
                        / kind geometry points vertices)
  (setq kind (nth 0 profile)
        geometry (nth 3 profile)
        vertices (nth 2 profile)
        points (nth 1 profile))
  (cond
    ((= kind "ELLIPSE")
     (if geometry
       (tf-create-ellipse-frame geometry layer style elevation owner space allow-entmake)
       (tf-create-polyline-frame (tf-points-to-vertices points)
                                 layer style elevation owner space allow-entmake)))
    ((= kind "CIRCLE")
     (if geometry
       (tf-create-circle-frame geometry layer style elevation owner space allow-entmake)
       (tf-create-polyline-frame (tf-points-to-vertices points)
                                 layer style elevation owner space allow-entmake)))
    (t
     (tf-create-polyline-frame
       (if vertices vertices (tf-points-to-vertices points))
       layer style elevation owner space allow-entmake)))
)

(defun tf-vla-update-frame-impl (frame vertices layer style elevation
                                 / object points vertex index bulge result)
  (setq object (vlax-ename->vla-object frame))
  (vla-put-Closed object :vlax-true)
  (vla-put-Elevation object elevation)
  (vla-put-Layer object layer)
  (vla-put-Color object (nth 4 style))
  (vla-put-Lineweight object (tf-dxf-lineweight (nth 5 style)))
  (setq points nil)
  (foreach vertex vertices
    (setq points (cons (list (nth 0 vertex) (nth 1 vertex)) points)))
  (setq points (reverse points))
  (vla-put-Coordinates object (tf-points-array points))
  (setq index 0)
  (foreach vertex vertices
    (setq bulge (nth 2 vertex))
    (vla-SetBulge object index (if (numberp bulge) bulge 0.0))
    (setq index (1+ index)))
  (tf-apply-entity-attrs frame style)
  t
)

(defun tf-vla-update-frame (frame vertices layer style elevation / result)
  (setq result
    (vl-catch-all-apply 'tf-vla-update-frame-impl
      (list frame vertices layer style elevation)))
  (and result (not (vl-catch-all-error-p result)) result)
)

(defun tf-update-ellipse-frame (frame geometry layer style
                                / data result)
  (if (and geometry
           frame
           (not (tf-erased-p frame))
           (setq data (entget frame))
           (= (cdr (assoc 0 data)) "ELLIPSE"))
    (progn
      (setq data (tf-dxf-set data 8 layer))
      (setq data (tf-dxf-set data 10 (nth 0 geometry)))
      (setq data (tf-dxf-set data 11 (nth 1 geometry)))
      (setq data (tf-dxf-set data 40 (min 1.0 (max 1e-6 (nth 2 geometry)))))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (if (not (vl-catch-all-error-p result))
        (progn
          (tf-apply-entity-attrs frame style)
          t)
        nil))
    nil)
)

(defun tf-update-circle-frame (frame geometry layer style
                               / data result)
  (if (and geometry
           frame
           (not (tf-erased-p frame))
           (setq data (entget frame))
           (= (cdr (assoc 0 data)) "CIRCLE"))
    (progn
      (setq data (tf-dxf-set data 8 layer))
      (setq data (tf-dxf-set data 10 (nth 0 geometry)))
      (setq data (tf-dxf-set data 40 (nth 1 geometry)))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (if (not (vl-catch-all-error-p result))
        (progn
          (tf-apply-entity-attrs frame style)
          t)
        nil))
    nil)
)

(defun tf-write-frame (frame profile layer style elevation owner space allow-entmake
                       / vertex-count owned result was-locked entity-type kind vertices
                         geometry points)
  (setq owned (tf-owned-by frame owner)
        kind (nth 0 profile)
        vertices (nth 2 profile)
        geometry (nth 3 profile)
        points (nth 1 profile))
  (if (and (= kind "ELLIPSE") (null geometry))
    (setq geometry (tf-ellipse-geometry points elevation)))
  (if (and (= kind "CIRCLE") (null geometry))
    (setq geometry (tf-circle-geometry points elevation)))
  (setq entity-type (if owned (tf-frame-entity-type frame) nil))
  (setq vertex-count
    (if (and owned (equal kind "POLYLINE") (equal entity-type "LWPOLYLINE"))
      (tf-poly-vertex-count frame)
      nil))
  (setq was-locked (tf-unlock-frame-layer layer))
  (setq result
    (cond
      ((and owned (= kind "ELLIPSE") geometry (equal entity-type "ELLIPSE")
            (tf-update-ellipse-frame frame geometry layer style))
       frame)
      ((and owned (= kind "CIRCLE") geometry (equal entity-type "CIRCLE")
            (tf-update-circle-frame frame geometry layer style))
       frame)
      ((and owned (= kind "POLYLINE") (equal entity-type "LWPOLYLINE")
            vertices vertex-count (= vertex-count (length vertices))
            (tf-vla-update-frame frame vertices layer style elevation))
       frame)
      ((and owned (tf-erased-p frame))
       ;; Never call entdel on an already-erased frame: it would undelete it.
       (tf-detach-frame-reactor frame)
       (tf-create-frame profile layer style elevation owner space allow-entmake))
      (owned
       (if (tf-erase-frame frame)
         (tf-create-frame profile layer style elevation owner space allow-entmake)
         nil))
      (t
       (tf-create-frame profile layer style elevation owner space allow-entmake))
    )
  )
  (if was-locked (tf-set-layer-locked layer t))
  result
)

(defun tf-space-object (entity / object document owner result owner-id entity-type)
  (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
  (if (not (vl-catch-all-error-p object))
    (progn
      (setq document (vl-catch-all-apply 'vla-get-Document (list object)))
      (if (vl-catch-all-error-p document)
        (setq document
          (vl-catch-all-apply 'vla-get-ActiveDocument
            (list (vlax-get-acad-object)))))
      (if (not (vl-catch-all-error-p document))
        (progn
          (setq owner-id (vl-catch-all-apply 'vla-get-OwnerId (list object)))
          (if (not (vl-catch-all-error-p owner-id))
            (setq owner
              (vl-catch-all-apply 'vla-ObjectIDToObject
                (list document owner-id))))
          ;; An ATTRIB is owned by its INSERT, not by the layout space.
          ;; Hop one level so frames can be created in the layout.
          (setq entity-type (cdr (assoc 0 (entget entity))))
          (if (and (not (vl-catch-all-error-p owner))
                   (= (strcase (if (tf-text-p entity-type) entity-type ""))
                      "ATTRIB"))
            (progn
              (setq owner-id (vl-catch-all-apply 'vla-get-OwnerId (list owner)))
              (if (not (vl-catch-all-error-p owner-id))
                (setq owner
                  (vl-catch-all-apply 'vla-ObjectIDToObject
                    (list document owner-id))))))
          (if (not (vl-catch-all-error-p owner))
            (setq result owner)))))
  )
  result
)

(defun tf-send-to-back-impl (entity / echo result)
  ;; DRAWORDER prints selection prompts even when driven from LISP. Suppress
  ;; them so batch updates and the self-test keep a readable command line.
  (setq echo (tf-safe-getvar "CMDECHO"))
  (if (numberp echo) (setvar "CMDECHO" 0))
  (setq result
    (vl-catch-all-apply 'vl-cmdf (list "_.DRAWORDER" entity "" "_B")))
  (if (numberp echo) (setvar "CMDECHO" echo))
  result
)

(defun tf-send-to-back (entity / data layer space was-locked)
  (setq data (if entity (entget entity) nil))
  (setq layer (if data (cdr (assoc 8 data)) nil))
  (setq space (if data (cdr (assoc 410 data)) nil))
  ;; DRAWORDER only works inside the active editing space. Frames created by
  ;; a batch or reload in another layout are ordered when that layout is
  ;; activated and refreshed.
  (if (and entity
           (or (null space)
               (equal (strcase space) (strcase (tf-active-space)))))
    (progn
      (setq was-locked (tf-unlock-frame-layer layer))
      (vl-catch-all-apply 'tf-send-to-back-impl (list entity))
      (if was-locked (tf-set-layer-locked layer t))))
  entity
)

(defun tf-write-aux-frame (entity aux key prefix profile layer style elevation text-handle space allow-entmake
                           / old-handle old-frame new-frame owner)
  (setq old-handle (tf-aux-get aux key))
  (setq old-frame (if old-handle (handent old-handle) nil))
  (setq owner (strcat prefix "|" text-handle))
  (if (not (tf-owned-by old-frame owner))
    (setq old-frame nil))
  (if (tf-profile-valid-p profile)
    (progn
      (setq new-frame
        (tf-write-frame old-frame profile layer style elevation owner space allow-entmake))
      (if new-frame
        (progn
          (tf-send-to-back new-frame)
          (setq aux (tf-aux-set aux key (cdr (assoc 5 (entget new-frame))))))
        (setq aux (tf-aux-set aux key nil))))
    (progn
      (if old-frame (tf-erase-frame old-frame))
      (setq aux (tf-aux-set aux key nil))))
  aux
)

(defun tf-apply-fill-attrs (entity layer style / data color trans)
  (setq data (entget entity))
  (if data
    (progn
      (setq color (tf-opt style "BGC")
            trans (tf-opt style "TRANS"))
      (setq data (tf-dxf-set data 8 layer))
      (setq data (tf-dxf-set data 62 color))
      (setq data (tf-dxf-remove data 420))
      (setq data (tf-dxf-set data 370 0))
      (setq data (tf-dxf-remove data 6))
      (setq data (tf-dxf-set data 48 1.0))
      (if (>= trans 0)
        (setq data (tf-dxf-set data 440 trans))
        (setq data (tf-dxf-remove data 440)))
      (setq data (tf-dxf-set data 60 (if *tf-frames-hidden* 1 0)))
      (entmod data))
    nil)
)

(defun tf-fill-entmake-data (points layer style / data color bg pattern scale angle offset)
  (setq color (tf-opt style "BGC")
        bg (tf-opt style "BG")
        pattern (tf-opt style "BGPAT"))
  (setq data
    (append
      (list
        '(0 . "HATCH")
        '(100 . "AcDbEntity")
        (cons 8 layer)
        (cons 62 color)
        '(100 . "AcDbHatch")
        '(10 0.0 0.0 0.0)
        '(210 0.0 0.0 1.0))
      (if (= bg 3)
        (list (cons 2 pattern) '(70 . 0) '(71 . 0))
        (list '(2 . "SOLID") '(70 . 1) '(71 . 0)))
      (list
        '(91 . 1)
        '(92 . 1)
        '(72 . 0)
        '(73 . 1)
        (cons 93 (length points)))
      (mapcar '(lambda (point) (cons 10 (list (car point) (cadr point) 0.0))) points)
      (list '(97 . 0))))
  ;; Pattern hatches need one or more pattern-line definitions. A standard
  ;; 45-degree line family is a safe generic fallback when only entmake is
  ;; available; the ActiveX path uses the actual predefined pattern name.
  (if (= bg 3)
    (progn
      (setq scale (tf-opt style "BGSCALE")
            angle (tf-opt style "BGANGLE")
            offset (* 0.125 scale))
      (setq data
        (append data
          (list
            '(75 . 0)
            '(76 . 1)
            (cons 52 angle)
            (cons 41 scale)
            '(77 . 0)
            '(78 . 1)
            (cons 53 (rem (+ 45.0 angle) 180.0))
            '(43 . 0.0)
            '(44 . 0.0)
            (cons 45 (- offset))
            (cons 46 offset)
            '(79 . 0)
            '(98 . 0)))))
    (setq data (append data (list '(75 . 1) '(76 . 1) '(98 . 0)))))
  data
)

(defun tf-aci-rgb (color)
  (cond
    ((= color 1) '(255 0 0))
    ((= color 2) '(255 255 0))
    ((= color 3) '(0 255 0))
    ((= color 4) '(0 255 255))
    ((= color 5) '(0 0 255))
    ((= color 6) '(255 0 255))
    ((= color 7) '(255 255 255))
    ((= color 8) '(128 128 128))
    ((= color 9) '(192 192 192))
    ((= color 250) '(51 51 51))
    ((= color 251) '(91 91 91))
    ((= color 252) '(132 132 132))
    ((= color 253) '(173 173 173))
    ((= color 254) '(214 214 214))
    ((= color 255) '(255 255 255))
    (t '(170 170 170)))
)

(defun tf-rgb-contrast (rgb / average)
  (setq average (/ (+ (car rgb) (cadr rgb) (caddr rgb)) 3.0))
  (if (> average 140.0) '(40 40 40) '(235 235 235))
)

(defun tf-fill-color-object (rgb / application version color result)
  (setq application (vl-catch-all-apply 'vlax-get-acad-object '()))
  (if (not (vl-catch-all-error-p application))
    (progn
      (setq version (substr (getvar "ACADVER") 1 2))
      (setq color
        (vl-catch-all-apply 'vla-getinterfaceobject
          (list application (strcat "AutoCAD.AcCmColor." version))))
      (if (or (vl-catch-all-error-p color) (null color))
        (setq color
          (vl-catch-all-apply 'vla-getinterfaceobject
            (list application "AutoCAD.AcCmColor"))))
      (if (not (or (vl-catch-all-error-p color) (null color)))
        (progn
          (setq result
            (vl-catch-all-apply 'vla-SetRGB
              (list color (car rgb) (cadr rgb) (caddr rgb))))
          (if (vl-catch-all-error-p result) nil color))
        nil)))
)

(defun tf-apply-gradient-props (hatch style / angle name rgb1 rgb2 col1 col2 result)
  (setq angle (tf-opt style "BGANGLE")
        name (tf-opt style "GRADNAME")
        rgb1 (tf-aci-rgb (tf-opt style "BGC"))
        rgb2 (tf-rgb-contrast rgb1))
  (vl-catch-all-apply 'vla-put-GradientName (list hatch name))
  (vl-catch-all-apply 'vla-put-GradientAngle
    (list hatch (* *tf-pi* (/ angle 180.0))))
  (setq col1 (tf-fill-color-object rgb1)
        col2 (tf-fill-color-object rgb2))
  (if col1
    (vl-catch-all-apply 'vla-put-GradientColor1 (list hatch col1)))
  (if col2
    (vl-catch-all-apply 'vla-put-GradientColor2 (list hatch col2)))
  t
)

(defun tf-vla-add-fill-hatch (space-object style / bg pattern hatch result)
  (setq bg (tf-opt style "BG")
        pattern (tf-opt style "BGPAT"))
  (cond
    ((= bg 3)
     (setq hatch
       (vl-catch-all-apply 'vla-AddHatch
         (list space-object 1 pattern :vlax-true)))
     (if (or (vl-catch-all-error-p hatch) (null hatch))
       (setq hatch
         (vl-catch-all-apply 'vla-AddHatch
           (list space-object 1 "ANSI31" :vlax-true))))
     (if (not (or (vl-catch-all-error-p hatch) (null hatch)))
       (progn
         (vl-catch-all-apply 'vla-put-PatternScale
           (list hatch (tf-opt style "BGSCALE")))
         (vl-catch-all-apply 'vla-put-PatternAngle
           (list hatch (* *tf-pi* (/ (tf-opt style "BGANGLE") 180.0)))))))
    ((= bg 4)
     (setq hatch
       (vl-catch-all-apply 'vla-AddHatch
         (list space-object 0 (tf-opt style "GRADNAME") :vlax-true 1)))
     (if (or (vl-catch-all-error-p hatch) (null hatch))
       (setq hatch
         (vl-catch-all-apply 'vla-AddHatch
           (list space-object 0 "LINEAR" :vlax-true 1))))
     (if (not (or (vl-catch-all-error-p hatch) (null hatch)))
       (tf-apply-gradient-props hatch style)))
    (t
     (setq hatch
       (vl-catch-all-apply 'vla-AddHatch
         (list space-object 1 "SOLID" :vlax-true)))
     (if (vl-catch-all-error-p hatch) (setq hatch nil))))
  (if (vl-catch-all-error-p hatch) nil hatch)
)

(defun tf-create-hatch (frame points layer style text-handle space allow-entmake
                        / space-object hatch loop object result data entity)
  (setq entity nil space-object space)
  (if (null space-object)
    (progn
      (setq object (vl-catch-all-apply 'vlax-get-acad-object '()))
      (if (not (vl-catch-all-error-p object))
        (progn
          (setq result (vl-catch-all-apply 'vla-get-ActiveDocument (list object)))
          (if (not (vl-catch-all-error-p result))
            (setq space-object
              (if (and (= (getvar "TILEMODE") 0) (= (getvar "CVPORT") 1))
                (vla-get-PaperSpace result)
                (vla-get-ModelSpace result))))))))
  (if (and space-object frame)
    (progn
      (setq hatch (tf-vla-add-fill-hatch space-object style))
      (if hatch
        (progn
          (setq loop (vlax-make-safearray vlax-vbObject '(0 . 0)))
          (vlax-safearray-put-element loop 0 (vlax-ename->vla-object frame))
          (setq result
            (vl-catch-all-apply 'vla-AppendOuterLoop (list hatch loop)))
          (if (vl-catch-all-error-p result)
            (setq result
              (vl-catch-all-apply 'vla-AppendOuterLoop
                (list hatch (vlax-make-variant loop)))))
          (if (not (vl-catch-all-error-p result))
            (progn
              (vl-catch-all-apply 'vla-Evaluate (list hatch))
              (setq result
                (vl-catch-all-apply 'vlax-vla-object->ename (list hatch)))
              (if (not (vl-catch-all-error-p result))
                (setq entity result))))
          ;; Never leave a half-built hatch in the drawing.
          (if (null entity)
            (vl-catch-all-apply 'vla-Delete (list hatch)))))))
  (if (and (null entity) allow-entmake)
    (progn
      (setq data (tf-fill-entmake-data points layer style))
      (setq entity (tf-entmake-entity data))
      ;; If a host rejects pattern hatch data, keep a solid background.
      (if (and (null entity) (>= (tf-opt style "BG") 3))
        (progn
          (setq data
            (tf-fill-entmake-data points layer (tf-opt-set style "BG" 1)))
          (setq entity (tf-entmake-entity data))))))
  (if entity
    (progn
      (tf-apply-fill-attrs entity layer style)
      (if (tf-set-xdata entity *tf-frame-app* (strcat "F4|" text-handle))
        (progn
          (tf-send-to-back entity)
          entity)
        (progn (tf-erase-frame entity) nil)))
    nil)
)

(defun tf-create-wipeout (frame layer style text-handle / before entity)
  (setq before (entlast))
  (setq entity nil)
  (if (and frame (not (tf-erased-p frame)))
    (progn
      (vl-catch-all-apply 'vl-cmdf
        (list "_.WIPEOUT" "_P" frame "_N"))
      (if (and (entlast) (not (equal (entlast) before)))
        (setq entity (entlast)))))
  (if (and entity (= (cdr (assoc 0 (entget entity))) "WIPEOUT"))
    (progn
      (tf-apply-fill-attrs entity layer style)
      (if (tf-set-xdata entity *tf-frame-app* (strcat "F4|" text-handle))
        (progn (tf-send-to-back entity) entity)
        (progn (tf-erase-frame entity) nil)))
    nil)
)

(defun tf-create-fill (frame profile layer style text-handle space allow-entmake / entity points)
  ;; The WIPEOUT command only works in the active space, and it expects a
  ;; polyline boundary. Native ellipse and circle frames use a HATCH instead.
  ;; For a frame in a non-current layout, use the ActiveX hatch fallback.
  (setq points (tf-profile-points profile))
  (if (and (= (tf-opt style "BG") 2) allow-entmake
           profile (equal (nth 0 profile) "POLYLINE"))
    (setq entity (tf-create-wipeout frame layer style text-handle)))
  (if (null entity)
    (setq entity
      (tf-create-hatch frame points layer style text-handle space allow-entmake)))
  entity
)

(defun tf-points-signature (points / index sum-x sum-y)
  ;; A compact geometry fingerprint. Associative hatches usually follow their
  ;; boundary, but not every host re-evaluates them; a changed signature forces
  ;; the fill to be rebuilt so it always matches the frame.
  (setq index 0 sum-x 0.0 sum-y 0.0)
  (foreach point points
    (setq sum-x (+ sum-x (* (1+ index) (car point)))
          sum-y (+ sum-y (* (1+ index) (cadr point))))
    (setq index (1+ index)))
  (strcat (itoa (length points)) ":"
          (tf-num->str sum-x) ":" (tf-num->str sum-y))
)

(defun tf-write-fill (entity aux frame profile layer style elevation text-handle space allow-entmake
                      / bg bgc old-handle old-frame old-mode old-color old-boundary boundary handle new-fill result was-locked sig old-sig points)
  (setq points (tf-profile-points profile)
        bg (tf-opt style "BG")
        bgc (tf-opt style "BGC")
        handle text-handle
        old-handle (tf-aux-get aux "FILL")
        old-frame (if old-handle (handent old-handle) nil)
        old-mode (tf-aux-get aux "FILLMODE")
        old-color (tf-aux-get aux "FILLCOLOR")
        old-boundary (tf-aux-get aux "FILLFRAME")
        old-sig (tf-aux-get aux "FILLGEOM")
        sig (if points
              (strcat (tf-points-signature points)
                      ":" (tf-num->str elevation)
                      ":" (tf-num->str bg)
                      ":" (tf-num->str bgc)
                      ":" (tf-opt style "BGPAT")
                      ":" (tf-num->str (tf-opt style "BGSCALE"))
                      ":" (tf-num->str (tf-opt style "BGANGLE"))
                      ":" (tf-opt style "GRADNAME"))
              nil)
        boundary (if (and frame (not (tf-erased-p frame)))
                   (cdr (assoc 5 (entget frame)))
                   nil))
  (if (not (tf-owned-entity-by old-frame (strcat "F4|" handle)))
    (setq old-frame nil))
  (setq was-locked (tf-unlock-frame-layer layer))
  (if (= bg 0)
    (progn
      (if old-frame (tf-erase-frame old-frame))
      (setq aux (tf-aux-set aux "FILL" nil))
      (setq aux (tf-aux-set aux "FILLMODE" nil))
      (setq aux (tf-aux-set aux "FILLCOLOR" nil))
      (setq aux (tf-aux-set aux "FILLFRAME" nil))
      (setq aux (tf-aux-set aux "FILLGEOM" nil)))
    (if (or (null old-frame)
            (not (equal old-mode (itoa bg)))
            (not (equal old-color (itoa bgc)))
            (not (equal old-boundary boundary))
            (not (equal old-sig sig))
            ;; A wipeout does not follow its boundary polyline reliably, so
            ;; rebuild it whenever the frame is refreshed in the active space.
            (and (= bg 2) allow-entmake))
      (progn
        (if old-frame (tf-erase-frame old-frame))
        (setq new-fill
          (tf-create-fill frame profile layer style text-handle space allow-entmake))
        (if new-fill
          (progn
            (setq aux (tf-aux-set aux "FILL" (cdr (assoc 5 (entget new-fill)))))
            (setq aux (tf-aux-set aux "FILLMODE" (itoa bg)))
            (setq aux (tf-aux-set aux "FILLCOLOR" (itoa bgc)))
            (setq aux (tf-aux-set aux "FILLFRAME" boundary))
            (setq aux (tf-aux-set aux "FILLGEOM" sig)))
          (progn
            (setq aux (tf-aux-set aux "FILL" nil))
            (setq aux (tf-aux-set aux "FILLMODE" nil))
            (setq aux (tf-aux-set aux "FILLCOLOR" nil))
            (setq aux (tf-aux-set aux "FILLFRAME" nil))
            (setq aux (tf-aux-set aux "FILLGEOM" nil)))))
      (progn
        (tf-apply-fill-attrs old-frame layer style)
        (setq aux (tf-aux-set aux "FILLFRAME" boundary))
        (setq aux (tf-aux-set aux "FILLGEOM" sig)))))
  (if was-locked (tf-set-layer-locked layer t))
  aux
)

;;; ---------------------------------------------------------------------------
;;; Group frames (one frame around several text objects)
;;; ---------------------------------------------------------------------------
(defun tf-group-handles (text / aux raw result item)
  (setq aux (tf-read-aux text)
        raw (tf-aux-get aux "GROUP")
        result nil)
  (if (tf-text-p raw)
    (foreach item (tf-split raw 44)
      (setq item (tf-trim item))
      (if (/= item "") (setq result (cons item result)))))
  (reverse result)
)

(defun tf-group-primary-handle (entity / value position)
  (setq value (if (and entity (not (tf-erased-p entity)))
                (tf-read-xdata-string entity *tf-group-app*)
                nil))
  (if (tf-text-p value)
    (progn
      (setq position (vl-string-search "|" value))
      (if position (substr value (+ position 2)) nil))
    nil)
)

(defun tf-group-primary (entity / handle)
  (setq handle (tf-group-primary-handle entity))
  (if handle (handent handle) nil)
)

(defun tf-group-primary-p (entity / aux)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (setq aux (tf-read-aux entity))
      (tf-text-p (tf-aux-get aux "GROUP")))
    nil)
)

(defun tf-group-effective-entity (entity / primary)
  ;; A secondary member has no frame link of its own; the primary text owns
  ;; the shared frame and must be refreshed instead.
  (if (and entity (not (tf-erased-p entity))
           (null (tf-read-style entity))
           (tf-group-primary-handle entity))
    (progn
      (setq primary (tf-group-primary entity))
      (if (and primary (not (tf-erased-p primary)) (not (equal primary entity)))
        primary
        entity))
    entity)
)

(defun tf-group-live-members (primary / result handle member primary-handle)
  (setq result nil
        primary-handle (cdr (assoc 5 (entget primary))))
  (foreach handle (tf-group-handles primary)
    (setq member (handent handle))
    (if (and member
             (not (tf-erased-p member))
             (equal (tf-group-primary-handle member) primary-handle))
      (setq result (cons member result))))
  (reverse result)
)

(defun tf-clear-group-xdata (entity / link)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (tf-clear-xdata entity *tf-group-app*)
      (setq link (tf-read-style entity))
      (if (null link)
        (vl-catch-all-apply 'tf-detach-reactor (list entity)))))
  t
)

(defun tf-clear-group-members (primary-handle / cleared entity)
  (setq cleared 0)
  (if (tf-text-p primary-handle)
    (foreach entity (tf-all-targets)
      (if (and entity
               (not (tf-erased-p entity))
               (equal (strcase (if (tf-group-primary-handle entity)
                                 (tf-group-primary-handle entity) ""))
                      (strcase primary-handle)))
        (progn
          (tf-clear-group-xdata entity)
          (setq cleared (1+ cleared))))))
  cleared
)

(defun tf-group-target (primary / primary-target members target min-x max-x min-y max-y
                                  width height text-height elevation content)
  (setq primary-target (tf-read-target primary (entget primary)))
  (if (null primary-target)
    nil
    (progn
      (setq min-x (- (nth 5 primary-target) (* 0.5 (nth 1 primary-target)))
            max-x (+ (nth 5 primary-target) (* 0.5 (nth 1 primary-target)))
            min-y (- (nth 6 primary-target) (* 0.5 (nth 2 primary-target)))
            max-y (+ (nth 6 primary-target) (* 0.5 (nth 2 primary-target)))
            text-height (nth 3 primary-target)
            elevation (nth 7 primary-target)
            content (car primary-target))
      (foreach member (tf-group-live-members primary)
        (setq target (tf-read-target member (entget member)))
        (if target
          (progn
            (setq min-x (min min-x (- (nth 5 target) (* 0.5 (nth 1 target))))
                  max-x (max max-x (+ (nth 5 target) (* 0.5 (nth 1 target))))
                  min-y (min min-y (- (nth 6 target) (* 0.5 (nth 2 target))))
                  max-y (max max-y (+ (nth 6 target) (* 0.5 (nth 2 target))))
                  text-height (max text-height (nth 3 target))))))
      (setq width (- max-x min-x)
            height (- max-y min-y))
      (if (<= width 1e-9) (setq width (max (nth 1 primary-target) 1e-9)))
      (if (<= height 1e-9) (setq height (max (nth 2 primary-target) 1e-9)))
      (list content width height (max text-height 0.1)
            0.0 (/ (+ min-x max-x) 2.0) (/ (+ min-y max-y) 2.0) elevation)))
)

(defun tf-target-for-frame (entity data / )
  (if (tf-group-primary-p entity)
    (tf-group-target entity)
    (tf-read-target entity data))
)

(defun tf-group-prune (primary / aux handles keep handle member primary-handle)
  (setq aux (tf-read-aux primary)
        handles (tf-group-handles primary)
        keep nil
        primary-handle (cdr (assoc 5 (entget primary))))
  (foreach handle handles
    (setq member (handent handle))
    (if (and member
             (not (tf-erased-p member))
             (equal (tf-group-primary-handle member) primary-handle))
      (setq keep (cons handle keep))
      (if (and member (not (tf-erased-p member)))
        (tf-clear-group-xdata member))))
  (if (/= (length keep) (length handles))
    (progn
      (tf-write-aux primary
        (tf-aux-set aux "GROUP"
                    (if keep (tf-join (reverse keep) ",") nil)))
      t)
    nil)
)

(defun tf-group-remove-member (primary handle / aux handles result item)
  (setq aux (tf-read-aux primary)
        handles (tf-group-handles primary)
        result nil)
  (foreach item handles
    (if (not (equal (strcase item) (strcase handle)))
      (setq result (cons item result))))
  (tf-write-aux primary
    (tf-aux-set aux "GROUP"
                (if result (tf-join (reverse result) ",") nil)))
  t
)

(defun tf-queue-group-refresh (handle)
  (if (and (tf-text-p handle)
           (not (member handle *tf-pending-group*)))
    (setq *tf-pending-group* (cons handle *tf-pending-group*)))
  handle
)

(defun tf-flush-group (/ handles handle primary link)
  (setq handles *tf-pending-group* *tf-pending-group* nil)
  (foreach handle handles
    (setq primary (handent handle))
    (if (and primary (not (tf-erased-p primary)) (setq link (tf-read-style primary)))
      (progn
        (tf-group-prune primary)
        (tf-refresh-text primary))
      (tf-clear-group-members handle)))
)

(defun tf-flush-erased (/ items item frame text)
  (setq items *tf-pending-erase* *tf-pending-erase* nil)
  (foreach item items
    (setq frame (handent (car item)))
    (setq text (handent (cdr item)))
    (if (and frame
             (or (null text) (tf-erased-p text))
             (tf-owned-frame frame (cdr item)))
      (tf-erase-frame frame))
    (if (or (null text) (tf-erased-p text))
      (progn
        (tf-clear-group-members (cdr item))
        (setq *tf-pending-group*
          (vl-remove-if '(lambda (handle) (equal handle (cdr item)))
                        *tf-pending-group*)))))
)

(defun c:TEXTFRAMEGROUP (/ selection targets entity valid primary primary-handle
                           secondaries handle result data)
  (tf-load-settings)
  (tf-load-presets)
  (setq selection (ssget (list (cons 0 (tf-target-types)))))
  (if (null selection)
    (princ "\nEncase: select two or more text objects to group.")
    (progn
      (setq targets (tf-selection-list selection)
            valid nil)
      (foreach entity targets
        (if (and entity (not (tf-erased-p entity)))
          (if (tf-read-target entity (entget entity))
            (setq valid (cons entity valid)))))
      (setq valid (reverse valid))
      (if (< (length valid) 2)
        (princ "\nEncase: select at least two supported text objects.")
        (progn
          (setq primary (car valid)
                secondaries (cdr valid)
                data nil)
          (foreach item valid
            (if (or (tf-group-primary-p item)
                    (tf-group-primary-handle item))
              (setq data t)))
          (if data
            (princ "\nEncase: selection already contains a grouped text object.")
            (progn
              ;; Remove existing individual frames first.
              (foreach entity valid
                (vl-catch-all-apply 'tf-remove-text-frame (list entity)))
              (setq primary-handle (cdr (assoc 5 (entget primary))))
              (setq *tf-busy* t)
              (tf-undo-start)
              ;; Store secondary handles on the primary, and membership XData
              ;; on each secondary member.
              (tf-write-aux primary
                (tf-aux-set (tf-read-aux primary) "GROUP"
                  (tf-join (mapcar '(lambda (item) (cdr (assoc 5 (entget item))))
                                   secondaries)
                           ",")))
              (foreach entity secondaries
                (tf-set-xdata entity *tf-group-app*
                  (strcat "G1|" primary-handle))
                (vl-catch-all-apply 'tf-attach-reactor (list entity)))
              (setq result (tf-apply-frame primary *tf-style*))
              (setq *tf-busy* nil)
              (tf-undo-end)
              (if (and result (not (vl-catch-all-error-p result)))
                (progn
                  (vl-catch-all-apply 'tf-attach-reactor (list primary))
                  (princ (strcat "\nEncase: grouped " (itoa (length valid))
                                 " text object(s) under one frame.")))
                (progn
                  (foreach entity secondaries
                    (tf-clear-group-xdata entity))
                  (tf-set-xdata-strings primary *tf-aux-app* nil)
                  (princ "\nEncase: could not create the group frame.")))))))))
  (princ)
)

(defun c:TEXTFRAMEUNGROUP (/ selection entities primary primaries handle style members
                             primary-link result count)
  (tf-load-settings)
  (setq selection (ssget (list (cons 0 (tf-target-types)))))
  (if (null selection)
    (princ "\nEncase: select a grouped text object.")
    (progn
      (setq entities (tf-selection-list selection)
            primaries nil)
      (foreach entity entities
        (setq primary
          (cond
            ((tf-group-primary-p entity) entity)
            ((tf-group-primary entity) (tf-group-primary entity))
            (t nil)))
        (if (and primary (not (tf-erased-p primary))
                 (not (member primary primaries)))
          (setq primaries (cons primary primaries))))
      (if (null primaries)
        (princ "\nEncase: no grouped text objects selected.")
        (progn
          (setq count 0)
          (foreach primary primaries
            (setq primary-link (tf-read-style primary)
                  style (if primary-link (nth 1 primary-link) *tf-style*)
                  members (tf-group-live-members primary))
            (setq *tf-busy* t)
            (tf-undo-start)
            (setq handle (cdr (assoc 5 (entget primary))))
            ;; Dissolve the membership links and remove the shared frame.
            (foreach entity members
              (tf-clear-group-xdata entity))
            (tf-group-remove-member primary handle)
            (tf-remove-text-frame primary)
            ;; Restore individual frames for every member.
            (foreach entity (cons primary members)
              (if (and entity (not (tf-erased-p entity)))
                (progn
                  (setq result (vl-catch-all-apply 'tf-apply-frame
                                 (list entity style)))
                  (if (and result (not (vl-catch-all-error-p result)))
                    (vl-catch-all-apply 'tf-attach-reactor (list entity))))))
            (setq *tf-busy* nil)
            (tf-undo-end)
            (setq count (1+ count)))
          (princ (strcat "\nEncase: ungrouped " (itoa count)
                         " group(s); individual frames restored."))))))
  (princ)
)

(defun tf-apply-frame-impl (entity style / data handle link frame target layer elevation new-frame link-string
                                 options-strings aux-strings aux space allow-entmake profile points
                                 outer-profile shadow shadow-x shadow-y shadow-profile manual
                                 old-link old-options old-aux gap text-height text-space link-ok
                                 result)
  (setq entity (tf-group-effective-entity entity)
        style (tf-style-normalize style))
  (if (and
        entity
        (not (tf-erased-p entity))
        (setq data (entget entity))
        (not (tf-layer-locked-p (cdr (assoc 8 data))))
        (setq target (tf-target-for-frame entity data)))
    (progn
      (setq handle (cdr (assoc 5 data)))
      (setq link (tf-link-parse (tf-read-xdata-string entity *tf-text-app*)))
      (if link
        (setq frame (tf-owned-frame (handent (car link)) handle))
      )
      (setq layer (tf-resolve-layer data style))
      (if (or (= (tf-opt style "LOCK") 1)
              (not (tf-layer-locked-p layer)))
        (progn
          (setq aux (tf-read-aux entity)
                manual (tf-manual-decode aux))
          (setq profile (tf-layout-profile-manual target style nil manual)
                points (tf-profile-points profile)
                elevation (nth 7 target)
                text-space (cdr (assoc 410 data))
                space (tf-space-object entity)
                allow-entmake
                  (equal (strcase (if text-space text-space "Model"))
                         (strcase (tf-active-space))))
          (setq new-frame
            (tf-write-frame frame profile layer style elevation
                            (strcat "F1|" handle) space allow-entmake))
          (if new-frame
            (progn
              (tf-send-to-back new-frame)
              (setq text-height (nth 3 target))
              (if (<= text-height 1e-9)
                (setq text-height
                  (max (nth 2 target)
                       (max (* (nth 1 target) 0.25) 0.1))))
              (setq gap (tf-style-gap style text-height))
              (setq outer-profile
                (if (> gap 1e-9)
                  (tf-layout-profile-manual target style t manual)
                  nil))
              (setq aux
                (tf-write-aux-frame entity aux "OUTER" "F2" outer-profile
                                    layer style elevation handle space allow-entmake))
              (setq shadow (tf-style-shadow style)
                    shadow-x (car shadow)
                    shadow-y (cadr shadow))
              (setq shadow-profile
                (if (or (> (abs shadow-x) 1e-9) (> (abs shadow-y) 1e-9))
                  (tf-profile-translate profile shadow-x shadow-y)
                  nil))
              (setq aux
                (tf-write-aux-frame entity aux "SHADOW" "F3" shadow-profile
                                    layer style elevation handle space allow-entmake))
              (setq aux
                (tf-write-fill entity aux new-frame profile layer style elevation
                               handle space allow-entmake))
              (setq link-string
                    (tf-link-encode (cdr (assoc 5 (entget new-frame))) style)
                    options-strings (tf-options-strings style)
                    aux-strings (tf-aux-strings aux)
                    old-link (tf-read-xdata-string entity *tf-text-app*)
                    old-options (tf-read-xdata-strings entity *tf-opts-app*)
                    old-aux (tf-read-xdata-strings entity *tf-aux-app*))
              (setq result
                (if (and (equal link-string old-link)
                         (equal options-strings old-options)
                         (equal aux-strings old-aux))
                  ;; Nothing changed; skip entmod to avoid reactor churn.
                  (progn (tf-cache-put handle link-string) t)
                  (progn
                    (setq link-ok t)
                    (if (not (equal link-string old-link))
                      (setq link-ok (tf-set-xdata entity *tf-text-app* link-string)))
                    (if link-ok
                      (progn
                        (if (not (equal options-strings old-options))
                          (tf-set-xdata-strings entity *tf-opts-app* options-strings))
                        (if (not (equal aux-strings old-aux))
                          (tf-set-xdata-strings entity *tf-aux-app* aux-strings))
                        (tf-cache-put handle link-string)
                        t)
                      (progn
                        ;; Do not leave an unlinked frame or its auxiliary
                        ;; entities behind for a fresh text.
                        (if (or (null frame)
                                (tf-erased-p frame)
                                (not (equal new-frame frame)))
                          (progn
                            (tf-erase-aux entity aux)
                            (tf-erase-frame new-frame)))
                        nil)))))
              (if result
                (progn
                  (if (and frame (not (equal frame new-frame)))
                    (tf-detach-frame-reactor frame))
                  (tf-attach-frame-reactor new-frame handle)
                  result)
                nil))
            nil))
        nil))
    nil
  )
)

(defun tf-apply-frame (entity style / saved-busy result)
  (setq saved-busy *tf-busy*
        *tf-busy* t)
  (setq result (tf-apply-frame-impl entity style))
  (setq *tf-busy* saved-busy)
  result
)

(defun tf-erase-aux (entity aux / specs spec key prefix handle frame owner)
  (setq specs '(("OUTER" . "F2") ("SHADOW" . "F3") ("FILL" . "F4")))
  (foreach spec specs
    (setq key (car spec) prefix (cdr spec))
    (setq handle (tf-aux-get aux key))
    (setq frame (if handle (handent handle) nil))
    (setq owner (strcat prefix "|" (cdr (assoc 5 (entget entity)))))
    (if (tf-owned-entity-by frame owner)
      (tf-erase-frame frame)))
  t
)

(defun tf-remove-text-frame (entity / data handle link frame aux cleared primary primary-link)
  (if (and entity
           (not (tf-erased-p entity))
           (setq data (entget entity))
           (not (tf-layer-locked-p (cdr (assoc 8 data)))))
    (progn
      (setq handle (cdr (assoc 5 data)))
      (setq link (tf-link-parse (tf-read-xdata-string entity *tf-text-app*)))
      (cond
        (link
         ;; A primary that owns a group releases its members first.
         (if (tf-group-primary-p entity)
           (progn
             (tf-clear-group-members handle)
             (tf-write-aux entity
               (tf-aux-set (tf-read-aux entity) "GROUP" nil))))
         (setq frame (handent (car link)))
         (if (tf-owned-frame frame handle)
           (if (not (tf-erase-frame frame))
             nil
             (progn
               (setq aux (tf-read-aux entity))
               (tf-erase-aux entity aux)
               (setq cleared (tf-clear-xdata entity *tf-text-app*))
               (tf-set-xdata-strings entity *tf-opts-app* nil)
               (tf-set-xdata-strings entity *tf-aux-app* nil)
               (if cleared
                 (progn (tf-cache-remove handle) t)
                 nil)))
           (progn
             (setq aux (tf-read-aux entity))
             (tf-erase-aux entity aux)
             (setq cleared (tf-clear-xdata entity *tf-text-app*))
             (tf-set-xdata-strings entity *tf-opts-app* nil)
             (tf-set-xdata-strings entity *tf-aux-app* nil)
             (if cleared
               (progn (tf-cache-remove handle) t)
               nil))))
        ((tf-group-primary-handle entity)
         ;; A secondary member leaves the group; the shared frame refreshes.
         (setq primary (tf-group-primary entity))
         (if (and primary (not (tf-erased-p primary)))
           (progn
             (tf-group-remove-member primary handle)
             (tf-clear-group-xdata entity)
             (if (setq primary-link (tf-read-style primary))
               (tf-refresh-text primary))
             t)
           (progn
             (tf-clear-group-xdata entity)
             t)))
        (t 'no-link)))
    nil
  )
)

;;; ---------------------------------------------------------------------------
;;; Reactors and automatic refresh
;;; ---------------------------------------------------------------------------
(defun tf-owner-ename (owner / result)
  (if (= (type owner) 'VLA-OBJECT)
    (progn
      (setq result (vl-catch-all-apply 'vlax-vla-object->ename (list owner)))
      (if (vl-catch-all-error-p result) nil result))
    owner)
)

;;; Text handle -> last link string. This is only a fallback for the erase
;;; reactor, because some hosts do not expose XData after an object is erased.
(defun tf-cache-put (handle link)
  (if (and handle link)
    (progn
      (setq *tf-links*
        (cons (cons handle link)
              (vl-remove-if '(lambda (pair) (equal (car pair) handle)) *tf-links*)))
      link)
    nil)
)

(defun tf-cache-get (handle / pair)
  (setq pair (assoc handle *tf-links*))
  (if pair (cdr pair) nil)
)

(defun tf-cache-remove (handle)
  (if handle
    (setq *tf-links*
      (vl-remove-if '(lambda (pair) (equal (car pair) handle)) *tf-links*)))
  nil
)

;;; vlr-reactors returns a list of reactor groups in AutoCAD and ZWCAD:
;;;   ((:VLR-Object-Reactor #<...> #<...>) (:VLR-Editor-Reactor #<...>))
;;; Flatten the groups so callers always iterate real reactor objects.
(defun tf-reactor-objects (type / result group reactor)
  (setq result nil)
  (foreach group (vlr-reactors type)
    (cond
      ((listp group)
       (foreach reactor (cdr group)
         (if (not (listp reactor))
           (setq result (cons reactor result)))))
      ((not (eq group type))
       (setq result (cons group result)))))
  (reverse result)
)

(defun tf-reactor-marker-p (data)
  (if (listp data)
    (equal (car data) *tf-marker*)
    (equal data *tf-marker*))
)

(defun tf-reactor-handle (reactor / data)
  (setq data (vlr-data reactor))
  (cond
    ((not (listp data)) nil)
    ((equal (cadr data) "FRAME") (caddr data))
    (t (cadr data)))
)

(defun tf-frame-marker-p (data)
  (and (tf-reactor-marker-p data)
       (equal (cadr data) "FRAME")
       (tf-text-p (caddr data)))
)

(defun tf-reactored-p (entity / found reactor owners owner)
  (setq found nil)
  (foreach reactor (tf-reactor-objects :vlr-object-reactor)
    (if (and (null found) (tf-reactor-marker-p (vlr-data reactor)))
      (progn
        (setq owners (vlr-owners reactor))
        (foreach owner owners
          (if (and (null found) (equal (tf-owner-ename owner) entity))
            (setq found reactor))))))
  found
)

(defun tf-attach-reactor (entity / reactor handle owners data callbacks)
  (if (tf-reactored-p entity)
    t
    (progn
      (setq handle (cdr (assoc 5 (entget entity))))
      (setq owners (list (vlax-ename->vla-object entity)))
      (setq data (list *tf-marker* handle))
      (setq callbacks
        '((:vlr-modified . tf-on-text-modified)
          (:vlr-erased . tf-on-text-erased)
          (:vlr-unerased . tf-on-text-unerased)))
      (setq reactor
        (vl-catch-all-apply 'vlr-object-reactor
          (list owners data callbacks)))
      (if (vl-catch-all-error-p reactor)
        (progn
          ;; Older hosts may not know :vlr-unerased.
          (setq callbacks
            '((:vlr-modified . tf-on-text-modified)
              (:vlr-erased . tf-on-text-erased)))
          (setq reactor
            (vl-catch-all-apply 'vlr-object-reactor
              (list owners data callbacks)))))
      (if (vl-catch-all-error-p reactor) nil reactor)))
)

(defun tf-detach-reactor (entity / reactor result)
  (setq reactor (tf-reactored-p entity))
  (if reactor
    (progn
      (setq result (vl-catch-all-apply 'vlr-remove (list reactor)))
      (if (vl-catch-all-error-p result) nil t))
    t)
)

(defun tf-attach-frame-reactor (frame handle / existing reactor owners data callbacks)
  (if (and frame handle (not (tf-erased-p frame)))
    (progn
      (setq existing (tf-reactored-p frame))
      (if existing
        (if (equal (vlr-data existing) (list *tf-marker* "FRAME" handle))
          (setq reactor existing)
          (progn
            (vl-catch-all-apply 'vlr-remove (list existing))
            (setq existing nil))))
      (if existing
        t
        (progn
          (setq owners (list (vlax-ename->vla-object frame)))
          (setq data (list *tf-marker* "FRAME" handle))
          (setq callbacks '((:vlr-modified . tf-on-frame-modified)))
          (setq reactor
            (vl-catch-all-apply 'vlr-object-reactor
              (list owners data callbacks)))
          (if (vl-catch-all-error-p reactor) nil reactor))))
    nil
  )
)

(defun tf-detach-frame-reactor (frame / reactor result)
  (if frame
    (progn
      (setq reactor (tf-reactored-p frame))
      (if (and reactor (tf-frame-marker-p (vlr-data reactor)))
        (progn
          (setq result (vl-catch-all-apply 'vlr-remove (list reactor)))
          (if (vl-catch-all-error-p result) nil t))
        t)))
  t
)

(defun tf-queue-frame (handle)
  (if (and (tf-text-p handle)
           (not (member handle *tf-pending-frame*)))
    (setq *tf-pending-frame* (cons handle *tf-pending-frame*)))
  handle
)

(defun tf-apply-manual-frame (frame handle / text data link style target base-profile
                                         base-bounds edited-bounds deltas aux current)
  (setq text (if handle (handent handle) nil))
  (if (and frame handle text
           (not (tf-erased-p frame))
           (not (tf-erased-p text))
           (setq data (entget text))
           (setq link (tf-read-style text))
           (equal (strcase (car link))
                  (strcase (cdr (assoc 5 (entget frame)))))
           (tf-owned-frame frame handle)
           (setq style (tf-style-normalize (nth 1 link)))
           (setq target (tf-target-for-frame text data)))
    (progn
      (setq base-profile (tf-layout-profile target style nil)
            base-bounds (tf-profile-local-bounds base-profile target style)
            edited-bounds (tf-frame-local-bounds frame target style))
      (if (and base-bounds edited-bounds)
        (progn
          (setq deltas
            (tf-manual-tidy
              (tf-manual-deltas base-bounds edited-bounds)
              base-bounds))
          (setq aux (tf-read-aux text)
                current (tf-read-xdata-strings text *tf-aux-app*))
          (setq aux (tf-aux-set aux "MANUAL" (tf-manual-encode deltas)))
          (if (not (equal (tf-aux-strings aux) current))
            (tf-write-aux text aux))
          (tf-refresh-text text)
          t)
        nil))
    nil
  )
)

(defun tf-flush-frame (/ handles handle text link frame result)
  (setq handles *tf-pending-frame* *tf-pending-frame* nil)
  (foreach handle handles
    (setq text (handent handle))
    (if (and text (not (tf-erased-p text)) (setq link (tf-read-style text)))
      (progn
        (setq frame (tf-owned-frame (handent (car link)) handle))
        (if (and frame (not (tf-erased-p frame)))
          (setq result
            (vl-catch-all-apply 'tf-apply-manual-frame (list frame handle)))
          (setq result
            (vl-catch-all-apply 'tf-refresh-text (list text))))
        (if (and (or (vl-catch-all-error-p result) (null result))
                 (not (eq result 'no-link)))
          (princ (strcat "\nEncase: could not rebuild resized frame for text "
                         handle ".")))))
  )
)

(defun tf-on-frame-modified (owner reactor parameters / frame handle result)
  (setq frame (tf-owner-ename owner)
        handle (tf-reactor-handle reactor))
  (if (and frame handle (not (tf-erased-p frame)) (not *tf-busy*))
    (if *tf-command-active*
      (tf-queue-frame handle)
      (progn
        (setq *tf-busy* t)
        (setq result
          (vl-catch-all-apply 'tf-apply-manual-frame (list frame handle)))
        (setq *tf-busy* nil)
        (if (vl-catch-all-error-p result)
          (tf-queue-frame handle)))))
  (princ)
)

(defun tf-active-space ()
  ;; In a paper-space layout CVPORT is 1 while in paper space and greater
  ;; than 1 while editing model space through a viewport.
  (if (and (= (getvar "TILEMODE") 0) (= (getvar "CVPORT") 1))
    (getvar "CTAB")
    "Model")
)

(defun tf-refresh-text (entity / link primary primary-link)
  (setq link (tf-read-style entity))
  (if link
    (tf-apply-frame entity (nth 1 link))
    (progn
      (setq primary (tf-group-primary entity))
      (if (and primary
               (not (tf-erased-p primary))
               (setq primary-link (tf-read-style primary)))
        (tf-apply-frame primary (nth 1 primary-link))
        'no-link))
  )
)

(defun tf-queue-refresh (entity / handle)
  (if (setq handle (cdr (assoc 5 (entget entity))))
    (if (not (member handle *tf-pending*))
      (setq *tf-pending* (cons handle *tf-pending*)))
  )
)

(defun tf-flush-pending (/ handles handle entity result)
  (setq handles *tf-pending* *tf-pending* nil)
  (foreach handle handles
    (setq entity (handent handle))
    (if (and entity (not (tf-erased-p entity)))
      (progn
        (setq result (vl-catch-all-apply 'tf-refresh-text (list entity)))
        (if (and (not (eq result 'no-link))
                 (or (vl-catch-all-error-p result) (null result)))
          (princ (strcat "\nEncase: could not refresh text " handle "."))))
    )
  )
)

(defun tf-on-text-modified (owner reactor parameters / entity result)
  (if (not *tf-busy*)
    (progn
      (setq entity (tf-owner-ename owner))
      (if (and entity (not (tf-erased-p entity)))
        (progn
          (setq *tf-busy* t)
          (setq result (vl-catch-all-apply 'tf-refresh-text (list entity)))
          (if (and (not (eq result 'no-link))
                   (or (vl-catch-all-error-p result) (null result)))
            (tf-queue-refresh entity))
          (setq *tf-busy* nil)))))
)

(defun tf-on-text-erased (owner reactor parameters / entity data link handle data-string
                                                               primary-handle)
  (setq entity (tf-owner-ename owner))
  (setq data (if entity
               (vl-catch-all-apply 'entget (list entity))
               nil))
  (if (vl-catch-all-error-p data) (setq data nil))
  (setq handle (if data (cdr (assoc 5 data)) (tf-reactor-handle reactor)))
  (setq primary-handle
    (if (and entity (not (tf-erased-p entity)))
      (tf-group-primary-handle entity)
      nil))
  (if (and primary-handle handle (not (equal (strcase primary-handle) (strcase handle))))
    (tf-queue-group-refresh primary-handle))
  (if handle
    (progn
      (setq data-string
        (if data
          (tf-read-xdata-string entity *tf-text-app*)
          (tf-cache-get handle)))
      (setq link (tf-link-parse data-string))
      (if link
        (setq *tf-pending-erase*
          (cons (cons (car link) handle) *tf-pending-erase*)))
      (tf-cache-remove handle)))
  (princ)
)

(defun tf-on-text-unerased (owner reactor parameters / entity)
  ;; The frame cleanup runs at command end. If the text is restored by UNDO,
  ;; queue a refresh and let the same command-end handler rebuild the frame.
  (setq entity (tf-owner-ename owner))
  (if (and entity (not (tf-erased-p entity)))
    (tf-queue-refresh entity))
  (princ)
)

(defun tf-own-command-p (name / upper)
  (setq upper (strcase (if (tf-text-p name) name "")))
  (or (wcmatch upper "TEXTFRAME*")
      (wcmatch upper "ENCASE*")
      (wcmatch upper "TFRAME*")))

(defun tf-on-command-start (reactor parameters / command)
  (setq *tf-command-active* t)
  (setq command (car parameters))
  (if (and *tf-auto-frame*
           (not *tf-busy*)
           (not (tf-own-command-p command))
           (not (wcmatch (strcase (if (tf-text-p command) command ""))
                         "UNDO,REDO,U,MREDO,OOPS")))
    (tf-auto-snapshot))
  (princ)
)

(defun tf-on-sysvar-changed (reactor parameters / name)
  (setq name (strcase (car parameters)))
  (if (member name '("CANNOSCALE" "ANNOALLVISIBLE" "DIMSCALE"))
    (setq *tf-anno-pending* t))
  (princ)
)

(defun tf-on-command-ended (reactor parameters)
  (setq *tf-command-active* nil)
  (if (not *tf-busy*)
    (progn
      (setq *tf-busy* t)
      (vl-catch-all-apply 'tf-flush-erased '())
      (vl-catch-all-apply 'tf-flush-group '())
      (vl-catch-all-apply 'tf-flush-pending '())
      (vl-catch-all-apply 'tf-flush-frame '())
      (vl-catch-all-apply 'tf-auto-frame-new '())
      (vl-catch-all-apply 'tf-anno-check '())
      (setq *tf-busy* nil)))
)

(defun tf-ensure-editor-reactor (/ found reactor)
  (setq found nil)
  (foreach reactor (tf-reactor-objects :vlr-editor-reactor)
    (if (and (null found) (equal (vlr-data reactor) *tf-marker*))
      (setq found reactor)))
  (if (null found)
    (setq found
      (vl-catch-all-apply 'vlr-editor-reactor
        (list *tf-marker*
              '((:vlr-commandWillStart . tf-on-command-start)
                (:vlr-commandEnded . tf-on-command-ended)
                (:vlr-commandCancelled . tf-on-command-ended)
                (:vlr-commandFailed . tf-on-command-ended))))))
  (if (vl-catch-all-error-p found) nil found)
)

(defun tf-ensure-sysvar-reactor (/ found reactor)
  (setq found nil)
  (foreach reactor (tf-reactor-objects :vlr-sysvar-reactor)
    (if (and (null found) (equal (vlr-data reactor) *tf-marker*))
      (setq found reactor)))
  (if (null found)
    (setq found
      (vl-catch-all-apply 'vlr-sysvar-reactor
        (list *tf-marker*
              '((:vlr-sysVarChanged . tf-on-sysvar-changed))))))
  (if (vl-catch-all-error-p found) nil found)
)

(defun tf-layout-names (/ names name result)
  (setq names (vl-catch-all-apply 'layoutlist '()))
  (if (or (vl-catch-all-error-p names) (null names))
    (progn
      (setq names nil)
      (setq result
        (vl-catch-all-apply 'vla-get-Layouts
          (list (vla-get-ActiveDocument (vlax-get-acad-object)))))
      (if (not (vl-catch-all-error-p result))
        (vlax-for name result
          (if (/= (strcase (vla-get-Name name)) "MODEL")
            (setq names (cons (vla-get-Name name) names)))))))
  (setq result '("Model"))
  (foreach name names
    (if (and (tf-text-p name)
             (/= (strcase name) "MODEL")
             (not (member name result)))
      (setq result (append result (list name)))))
  result
)

(defun tf-handles-in-space (space types / selection index entity data result)
  (setq result nil index 0 *tf-handles-error* nil)
  (setq selection
    (vl-catch-all-apply 'ssget
      (list "_X" (list (cons 0 types) (cons 410 space)))))
  (if (vl-catch-all-error-p selection)
    (setq selection nil *tf-handles-error* t))
  (if selection
    (progn
      (repeat (sslength selection)
        (setq entity (ssname selection index))
        (setq data (entget entity))
        (if (and data (setq data (cdr (assoc 5 data))))
          (setq result (cons data result)))
        (setq index (1+ index)))))
  result
)

(defun tf-text-handles-in-space (space)
  (tf-handles-in-space space (tf-target-types))
)

(defun tf-reload-space (space refresh / selection index entity link count link-string handle
                                            owner parts owner-entity owner-data owner-type)
  (setq selection
    (vl-catch-all-apply 'ssget
      (list "_X" (list (cons 0 (tf-target-types)) (cons 410 space)))))
  (if (vl-catch-all-error-p selection) (setq selection nil))
  (setq index 0 count 0)
  (if selection
    (progn
      (repeat (sslength selection)
        (setq entity (ssname selection index))
        (setq link-string (tf-read-xdata-string entity *tf-text-app*))
        (setq link (tf-link-parse link-string))
        (cond
          (link
           (setq handle (cdr (assoc 5 (entget entity))))
           (tf-cache-put handle link-string)
           (vl-catch-all-apply 'tf-attach-reactor (list entity))
           ;; Load-time reconnection stays cheap; the explicit RELOAD
           ;; command also rebuilds frames that are missing or out of date.
           (if refresh
             (vl-catch-all-apply 'tf-refresh-text (list entity)))
           (setq count (1+ count)))
          ((tf-group-primary-handle entity)
           (vl-catch-all-apply 'tf-attach-reactor (list entity))))
        (setq index (1+ index)))))
  ;; Restore reactors for group primaries and arbitrary framed objects.
  (foreach entity (tf-frame-entities-in-space space)
    (setq owner (tf-read-xdata-string entity *tf-frame-app*))
    (if owner
      (progn
        (setq parts (tf-owner-prefix-and-handle owner))
        (if (and (equal (car parts) "F1") (cadr parts))
          (progn
            (setq owner-entity (handent (cadr parts)))
            (if (and owner-entity (not (tf-erased-p owner-entity)))
              (progn
                (vl-catch-all-apply 'tf-attach-reactor (list owner-entity))
                (vl-catch-all-apply 'tf-attach-frame-reactor
                                    (list entity (cadr parts)))
                (setq owner-data (entget owner-entity)
                      owner-type (if owner-data (cdr (assoc 0 owner-data)) ""))
                (if (and refresh
                         (not (wcmatch (strcase owner-type)
                                       (strcase (tf-target-types))))
                         (tf-read-style owner-entity))
                  (progn
                    (vl-catch-all-apply 'tf-refresh-text (list owner-entity))
                    (setq count (1+ count)))))))))))
  count
)

(defun tf-reload-current-space (refresh)
  (tf-reload-space (tf-active-space) refresh)
)

(defun tf-reload-all (refresh / count space)
  (setq count 0)
  (foreach space (tf-layout-names)
    (setq count (+ count (tf-reload-space space refresh))))
  count
)

;;; ---------------------------------------------------------------------------
;;; Automatic framing and annotation refresh
;;; ---------------------------------------------------------------------------
(defun tf-auto-snapshot (/ space)
  (setq *tf-auto-armed* nil
        *tf-auto-before* nil
        *tf-auto-space* nil)
  (if *tf-auto-frame*
    (progn
      (setq space (tf-active-space))
      (setq *tf-auto-space* space
            *tf-auto-before* (tf-handles-in-space space (tf-auto-types))
            *tf-auto-armed* (not *tf-handles-error*))))
  *tf-auto-armed*
)

(defun tf-apply-auto-targets (targets / count skipped entity style result)
  (tf-load-presets)
  (setq count 0 skipped 0)
  (foreach entity targets
    (if (and entity (not (tf-erased-p entity)))
      (progn
        (setq style (tf-rule-style-for-entity entity))
        (setq result (vl-catch-all-apply 'tf-apply-frame (list entity style)))
        (if (and result (not (vl-catch-all-error-p result)))
          (progn
            (setq count (1+ count))
            (vl-catch-all-apply 'tf-attach-reactor (list entity)))
          (setq skipped (1+ skipped))))))
  (list count skipped)
)

(defun tf-auto-frame-new (/ space after handles targets result)
  (if *tf-auto-armed*
    (progn
      (if (and *tf-auto-frame*
               *tf-auto-space*
               (equal (strcase *tf-auto-space*) (strcase (tf-active-space))))
        (progn
          (setq after (tf-handles-in-space *tf-auto-space* (tf-auto-types)))
          (if (not *tf-handles-error*)
            (progn
              (setq handles
                (vl-remove-if '(lambda (handle) (member handle *tf-auto-before*))
                              after))
              (setq targets
                (vl-remove-if 'null (mapcar 'handent handles)))
              (if targets
                (progn
                  (tf-undo-start)
                  (setq result (tf-apply-auto-targets targets))
                  (tf-undo-end)
                  (if (> (car result) 0)
                    (princ (strcat "\nEncase: auto-framed " (itoa (car result))
                                   " new text object(s).")))))))))
      (setq *tf-auto-armed* nil
            *tf-auto-before* nil
            *tf-auto-space* nil)))
  t
)

(defun tf-anno-check (/ scale)
  (setq scale (vl-catch-all-apply 'getvar (list "CANNOSCALE")))
  (if (vl-catch-all-error-p scale)
    (setq scale nil))
  (if (and *tf-anno-refresh*
           scale
           (or *tf-anno-pending*
               (and *tf-last-annoscale*
                    (not (equal scale *tf-last-annoscale*)))))
    (progn
      (setq *tf-anno-pending* nil)
      (vl-catch-all-apply 'tf-reload-space
        (list (tf-active-space) t))))
  (setq *tf-last-annoscale* scale)
)

;;; ---------------------------------------------------------------------------
;;; Show / hide frames
;;; ---------------------------------------------------------------------------
(defun tf-frame-entities-in-space (space / selection)
  (setq selection
    (vl-catch-all-apply 'ssget
      (list "_X" (list (cons 0 *tf-frame-types*) (cons 410 space)))))
  (if (vl-catch-all-error-p selection) (setq selection nil))
  (tf-selection-list selection)
)

(defun tf-show-hide-entity (entity hidden / data result layer was-locked)
  (setq data (entget entity))
  (if data
    (progn
      (setq layer (cdr (assoc 8 data)))
      (setq was-locked (tf-unlock-frame-layer layer))
      ;; Keep group 60 explicit. Some hosts ignore removal of an existing
      ;; visibility flag during entmod, leaving the frame hidden.
      (setq data (tf-dxf-set data 60 (if hidden 1 0)))
      (setq result (vl-catch-all-apply 'entmod (list data)))
      (if (and result (not (vl-catch-all-error-p result)))
        (vl-catch-all-apply 'entupd (list entity)))
      (if was-locked (tf-set-layer-locked layer t))
      (and result (not (vl-catch-all-error-p result)))))
)

(defun tf-set-frame-visibility (hidden / count entity owner space)
  (setq count 0)
  (foreach space (tf-layout-names)
    (foreach entity (tf-frame-entities-in-space space)
      (setq owner (tf-read-xdata-string entity *tf-frame-app*))
      (if owner
        (if (tf-show-hide-entity entity hidden)
          (setq count (1+ count))))))
  (setq *tf-frames-hidden* hidden)
  (tf-save-settings *tf-style*)
  count
)

;;; ---------------------------------------------------------------------------
;;; Orphan cleanup
;;; ---------------------------------------------------------------------------
(defun tf-aux-key-for-prefix (prefix)
  (cond
    ((= prefix "F2") "OUTER")
    ((= prefix "F3") "SHADOW")
    ((= prefix "F4") "FILL")
    (t nil))
)

(defun tf-handle-in-list-p (handle handles / found item)
  (setq found nil)
  (foreach item handles
    (if (equal (strcase item) (strcase handle))
      (setq found t)))
  found
)

(defun tf-entity-bbox (entity / object minimum maximum result)
  (if (and entity (not (tf-erased-p entity)))
    (progn
      (setq object (vl-catch-all-apply 'vlax-ename->vla-object (list entity)))
      (if (not (vl-catch-all-error-p object))
        (progn
          (setq result
            (vl-catch-all-apply 'vla-getboundingbox
              (list object 'minimum 'maximum)))
          (if (not (vl-catch-all-error-p result))
            (setq result
              (list (vlax-safearray->list minimum)
                    (vlax-safearray->list maximum))))))))
  result
)

(defun tf-bbox-contains-p (outer inner tolerance)
  (and outer inner
       (<= (- (car (car outer)) tolerance) (car (car inner)))
       (<= (- (cadr (car outer)) tolerance) (cadr (car inner)))
       (>= (+ (car (cadr outer)) tolerance) (car (cadr inner)))
       (>= (+ (cadr (cadr outer)) tolerance) (cadr (cadr inner))))
)

(defun tf-bbox-center-distance (a b / ax ay bx by)
  (if (and a b)
    (progn
      (setq ax (/ (+ (car (car a)) (car (cadr a))) 2.0)
            ay (/ (+ (cadr (car a)) (cadr (cadr a))) 2.0)
            bx (/ (+ (car (car b)) (car (cadr b))) 2.0)
            by (/ (+ (cadr (car b)) (cadr (cadr b))) 2.0))
      (distance (list ax ay) (list bx by)))
    1e12)
)

(defun tf-repair-copied-frames (space / orphans repaired entity owner parts prefix handle
                                       owner-text link frame-handle text-handle linked-frame
                                       linked-owner linked-owner-text text-bbox candidate
                                       fbbox distance best best-distance used)
  (setq orphans nil repaired 0 used nil)
  ;; Frames owned by a live text that no longer points to them are copy or
  ;; duplicate candidates.
  (foreach entity (tf-frame-entities-in-space space)
    (setq owner (tf-read-xdata-string entity *tf-frame-app*))
    (if owner
      (progn
        (setq parts (tf-owner-prefix-and-handle owner))
        (if (and (equal (car parts) "F1") (cadr parts))
          (progn
            (setq handle (cadr parts)
                  owner-text (handent handle)
                  frame-handle (cdr (assoc 5 (entget entity))))
            (if (and owner-text (not (tf-erased-p owner-text))
                     (setq link (tf-read-style owner-text))
                     (not (equal (strcase (car link)) (strcase frame-handle))))
              (setq orphans (cons (list entity frame-handle handle) orphans))))))))
  ;; Texts whose link points at a live frame owned by another (original) text
  ;; are copied texts; pair each with the matching copied frame by proximity.
  (foreach entity (tf-linked-entities-in-space space)
    (if (setq link (tf-read-style entity))
      (progn
        (setq linked-frame (handent (car link))
              text-handle (cdr (assoc 5 (entget entity))))
        (if (and linked-frame (not (tf-erased-p linked-frame)))
          (progn
            (setq linked-owner (tf-owner-handle
                                 (tf-read-xdata-string linked-frame *tf-frame-app*)))
            (if (and linked-owner
                     (not (equal (strcase linked-owner) (strcase text-handle)))
                     (setq linked-owner-text (handent linked-owner))
                     linked-owner-text
                     (not (tf-erased-p linked-owner-text)))
              (progn
                (setq text-bbox (tf-entity-bbox entity)
                      best nil best-distance nil)
                (foreach candidate orphans
                  (if (and (equal (strcase (nth 2 candidate)) (strcase linked-owner))
                           (not (member (nth 0 candidate) used)))
                    (progn
                      (setq fbbox (tf-entity-bbox (nth 0 candidate))
                            distance
                              (if (and fbbox text-bbox
                                       (tf-bbox-contains-p fbbox text-bbox 1e-6))
                                0.0
                                (+ 1e9 (tf-bbox-center-distance fbbox text-bbox))))
                      (if (or (null best-distance) (< distance best-distance))
                        (setq best candidate best-distance distance)))))
                (if best
                  (progn
                    (setq frame-handle (nth 1 best)
                          candidate (nth 0 best))
                    (tf-set-xdata candidate *tf-frame-app* (strcat "F1|" text-handle))
                    (setq link (tf-link-encode frame-handle (nth 1 link)))
                    (tf-set-xdata entity *tf-text-app* link)
                    (tf-cache-put text-handle link)
                    (vl-catch-all-apply 'tf-apply-frame (list entity (nth 1 (tf-link-parse link))))
                    (vl-catch-all-apply 'tf-attach-reactor (list entity))
                    (setq used (cons candidate used)
                          repaired (1+ repaired)))))))))))
  repaired
)

(defun tf-clean-groups (space / count entity primary handle link frame result)
  (setq count 0)
  ;; Validate secondary membership links.
  (foreach entity (tf-targets-in-space space)
    (if (tf-group-primary-handle entity)
      (progn
        (setq primary (tf-group-primary entity)
              handle (cdr (assoc 5 (entget entity))))
        (if (or (null primary)
                (tf-erased-p primary)
                (not (tf-handle-in-list-p handle (tf-group-handles primary)))
                (null (tf-read-style primary)))
          (tf-clear-group-xdata entity)))))
  ;; Prune dead or mismatched members, then refresh broken group frames.
  (foreach entity (tf-targets-in-space space)
    (if (tf-group-primary-p entity)
      (progn
        (if (tf-group-prune entity) (setq count (1+ count)))
        (setq link (tf-read-style entity)
              frame (if link (handent (car link)) nil))
        (if (or (null frame)
                (tf-erased-p frame)
                (not (tf-owned-frame frame (cdr (assoc 5 (entget entity))))))
          (progn
            (setq result
              (vl-catch-all-apply 'tf-apply-frame
                (list entity (if link (nth 1 link) *tf-style*))))
            (if (and result (not (vl-catch-all-error-p result)))
              (setq count (1+ count))))))))
  count
)

(defun tf-clean-space (space / removed rebuilt entity owner parts prefix handle text link frame aux key expected current result)
  (setq removed 0 rebuilt (tf-repair-copied-frames space))
  (setq rebuilt (+ rebuilt (tf-clean-groups space)))
  (foreach entity (tf-frame-entities-in-space space)
    (setq owner (tf-read-xdata-string entity *tf-frame-app*))
    (if owner
      (progn
        (setq parts (tf-owner-prefix-and-handle owner))
        (setq prefix (car parts) handle (cadr parts))
        (if (= prefix "F1")
          (progn
            (setq text (if handle (handent handle) nil))
            (if (or (null text) (tf-erased-p text))
              (progn
                (tf-erase-frame entity)
                (setq removed (1+ removed)))
              (progn
                (setq link (tf-read-style text))
                (setq current (cdr (assoc 5 (entget entity))))
                (if (or (null link)
                        (not (equal (strcase (car link)) (strcase current))))
                  (progn
                    (tf-erase-frame entity)
                    (setq removed (1+ removed)))
                  (progn
                    (vl-catch-all-apply 'tf-attach-reactor (list text))
                    (vl-catch-all-apply 'tf-attach-frame-reactor (list entity handle)))))))
          (progn
            (setq key (tf-aux-key-for-prefix prefix))
            (setq text (if handle (handent handle) nil))
            (if (or (null key) (null text) (tf-erased-p text))
              (progn
                (tf-erase-frame entity)
                (setq removed (1+ removed)))
              (progn
                (setq aux (tf-read-aux text))
                (setq expected (tf-aux-get aux key))
                (setq current (cdr (assoc 5 (entget entity))))
                (if (not (equal (strcase (if expected expected ""))
                                (strcase (if current current ""))))
                  (progn
                    (tf-erase-frame entity)
                    (setq removed (1+ removed)))))))))))
  ;; Repair links whose frame is missing or no longer owned by the text.
  (foreach text (tf-linked-entities-in-space space)
    (setq link (tf-read-style text))
    (if link
      (progn
        (setq frame (handent (car link)))
        (if (or (null frame)
                (tf-erased-p frame)
                (not (tf-owned-frame frame (cdr (assoc 5 (entget text))))))
          (progn
            (setq result (vl-catch-all-apply 'tf-apply-frame
                           (list text (nth 1 link))))
            (if (and result (not (vl-catch-all-error-p result)))
              (setq rebuilt (1+ rebuilt))))))))
  (list removed rebuilt)
)

(defun tf-clean-orphans (/ removed rebuilt result space)
  (setq removed 0 rebuilt 0)
  (foreach space (tf-layout-names)
    (setq result (tf-clean-space space))
    (setq removed (+ removed (car result))
          rebuilt (+ rebuilt (cadr result))))
  (list removed rebuilt)
)

(defun tf-select-texts (/ selection result index entity data entity-type)
  ;; First honor an implied selection. It may include arbitrary framed
  ;; objects (frame-any-object), so keep supported text types or any entity
  ;; that already carries a TEXTFRAMER link.
  (setq selection (vl-catch-all-apply 'ssget (list "_I")))
  (if (vl-catch-all-error-p selection) (setq selection nil))
  (if selection
    (progn
      (setq result (ssadd) index 0)
      (repeat (sslength selection)
        (setq entity (ssname selection index)
              data (entget entity)
              entity-type (if data (cdr (assoc 0 data)) nil))
        (if (or (and (tf-text-p entity-type)
                     (wcmatch (strcase entity-type) (strcase (tf-target-types))))
                (tf-read-style entity))
          (ssadd entity result))
        (setq index (1+ index)))
      (if (> (sslength result) 0)
        (setq selection result)
        (setq selection nil))))
  (if (null selection)
    (progn
      (setq selection
        (vl-catch-all-apply 'ssget
          (list (list (cons 0 (tf-target-types))))))
      (if (vl-catch-all-error-p selection) (setq selection nil))))
  selection
)

(defun tf-style-for-selection (selection / index entity link style found)
  (setq style *tf-style* found nil index 0)
  (repeat (sslength selection)
    (if (null found)
      (progn
        (setq entity (ssname selection index))
        (setq link (tf-link-parse (tf-read-xdata-string entity *tf-text-app*)))
        (if link (setq style (nth 1 link) found t))))
    (setq index (1+ index)))
  style
)

;;; ---------------------------------------------------------------------------
;;; DCL file and dialog
;;; ---------------------------------------------------------------------------
(defun tf-dcl-dir (/ base)
  (setq base (getenv "TEMP"))
  (if (or (null base) (= base ""))
    (setq base (getvar "TEMPPREFIX")))
  (if (or (null base) (= base ""))
    (setq base "."))
  (if (not (tf-trailing-slash-p base))
    (setq base (strcat base "\\")))
  (strcat base "TextFramer")
)

(defun tf-write-dcl-to (directory / path file line)
  (if (not (vl-file-directory-p directory))
    (vl-catch-all-apply 'vl-mkdir (list directory)))
  (setq path (strcat directory "\\TextFramer.dcl"))
  (setq file (open path "w"))
  (if file
    (progn
      (foreach line *tf-dcl-lines*
        (write-line line file))
      (close file)
      path)
    nil)
)

(defun tf-ensure-dcl (/ path)
  (setq path (tf-write-dcl-to (tf-dcl-dir)))
  (if (null path)
    (setq path (tf-write-dcl-to (tf-settings-dir))))
  path
)

(defun tf-slash-path (path)
  (while (vl-string-search "\\" path)
    (setq path (vl-string-subst "/" "\\" path)))
  path
)

(defun tf-round (value)
  (fix (if (>= value 0.0) (+ value 0.5) (- value 0.5)))
)

(defun tf-image-point (point center-x center-y image-cx image-cy scale width height)
  (list
    (max 0 (min width (tf-round (+ image-cx (* (- (car point) center-x) scale)))))
    (max 0 (min height (tf-round (- image-cy (* (- (cadr point) center-y) scale))))))
)

(defun tf-image-polygon
       (points center-x center-y image-cx image-cy scale width height color
        / count index point next p1 p2)
  (setq count (length points) index 0)
  (while (< index count)
    (setq point (nth index points)
          next (nth (rem (1+ index) count) points)
          p1 (tf-image-point point center-x center-y image-cx image-cy scale width height)
          p2 (tf-image-point next center-x center-y image-cx image-cy scale width height))
    (vector_image (car p1) (cadr p1) (car p2) (cadr p2) color)
    (setq index (1+ index)))
)

(defun tf-preview (style / width height text-width text-height pads pad-l pad-r pad-t pad-b
                          preview-scale points outer-points shadow-points gap shadow shadow-x shadow-y
                          min-x max-x min-y max-y span-x span-y scale center-x center-y
                          image-cx image-cy color frame-color fill-color all-points
                          count index point next p1 p2 left right line-index line-y)
  (setq width (dimx_tile "preview")
        height (dimy_tile "preview"))
  (if (or (null width) (< width 10)) (setq width 320))
  (if (or (null height) (< height 10)) (setq height 130))
  (setq text-width (* width 0.46)
        text-height (* height 0.18)
        preview-scale (/ text-height (max 0.1 *tf-preview-height*))
        pads (tf-style-padding style *tf-preview-height*)
        pad-l (* (nth 0 pads) preview-scale)
        pad-r (* (nth 1 pads) preview-scale)
        pad-t (* (nth 2 pads) preview-scale)
        pad-b (* (nth 3 pads) preview-scale)
        points (tf-shape-build-xy (nth 0 style) text-width text-height
                                  pad-l pad-r pad-t pad-b (nth 2 style))
        gap (* (tf-style-gap style *tf-preview-height*) preview-scale)
        outer-points
          (if (> gap 1e-9)
            (tf-shape-build-xy (nth 0 style) text-width text-height
                               (+ pad-l gap) (+ pad-r gap)
                               (+ pad-t gap) (+ pad-b gap)
                               (nth 2 style))
            nil)
        shadow (tf-style-shadow style)
        shadow-x (* (car shadow) preview-scale)
        shadow-y (* (cadr shadow) preview-scale)
        shadow-points
          (if (or (> (abs shadow-x) 1e-9) (> (abs shadow-y) 1e-9))
            (tf-translate-points points shadow-x shadow-y)
            nil))
  (setq all-points points)
  (if outer-points (setq all-points (append all-points outer-points)))
  (if shadow-points (setq all-points (append all-points shadow-points)))
  (setq min-x (- (/ text-width 2.0)) max-x (/ text-width 2.0)
        min-y (- (/ text-height 2.0)) max-y (/ text-height 2.0))
  (foreach point all-points
    (setq min-x (min min-x (car point))
          max-x (max max-x (car point))
          min-y (min min-y (cadr point))
          max-y (max max-y (cadr point))))
  (setq span-x (- max-x min-x)
        span-y (- max-y min-y))
  (if (<= span-x 1e-9) (setq span-x 1.0))
  (if (<= span-y 1e-9) (setq span-y 1.0))
  (setq scale (min (/ (* width 0.84) span-x) (/ (* height 0.76) span-y)))
  (setq center-x (/ (+ min-x max-x) 2.0)
        center-y (/ (+ min-y max-y) 2.0)
        image-cx (/ width 2.0)
        image-cy (/ height 2.0))
  (setq color (nth 4 style))
  (if (or (< color 1) (> color 255)) (setq color 7))
  (if (>= (tf-opt style "TC") 0) (setq color 7))
  (setq fill-color 8)
  (start_image "preview")
  (fill_image 0 0 width height 0)
  ;; Approximate the background fill as a rectangle behind the text.
  (if (> (tf-opt style "BG") 0)
    (progn
      (setq p1 (tf-image-point (list (- (/ text-width 2.0)) (- (/ text-height 2.0)))
                 center-x center-y image-cx image-cy scale width height)
            p2 (tf-image-point (list (/ text-width 2.0) (/ text-height 2.0))
                 center-x center-y image-cx image-cy scale width height))
      (fill_image (min (car p1) (car p2)) (min (cadr p1) (cadr p2))
                  (max (car p1) (car p2)) (max (cadr p1) (cadr p2))
                  fill-color)))
  ;; Inner text box and a few text lines.
  (setq p1 (tf-image-point (list (- (/ text-width 2.0)) (- (/ text-height 2.0)))
             center-x center-y image-cx image-cy scale width height)
        p2 (tf-image-point (list (/ text-width 2.0) (- (/ text-height 2.0)))
             center-x center-y image-cx image-cy scale width height))
  (vector_image (car p1) (cadr p1) (car p2) (cadr p2) 8)
  (setq p1 (tf-image-point (list (/ text-width 2.0) (- (/ text-height 2.0)))
             center-x center-y image-cx image-cy scale width height)
        p2 (tf-image-point (list (/ text-width 2.0) (/ text-height 2.0))
             center-x center-y image-cx image-cy scale width height))
  (vector_image (car p1) (cadr p1) (car p2) (cadr p2) 8)
  (setq p1 (tf-image-point (list (/ text-width 2.0) (/ text-height 2.0))
             center-x center-y image-cx image-cy scale width height)
        p2 (tf-image-point (list (- (/ text-width 2.0)) (/ text-height 2.0))
             center-x center-y image-cx image-cy scale width height))
  (vector_image (car p1) (cadr p1) (car p2) (cadr p2) 8)
  (setq p1 (tf-image-point (list (- (/ text-width 2.0)) (/ text-height 2.0))
             center-x center-y image-cx image-cy scale width height)
        p2 (tf-image-point (list (- (/ text-width 2.0)) (- (/ text-height 2.0)))
             center-x center-y image-cx image-cy scale width height))
  (vector_image (car p1) (cadr p1) (car p2) (cadr p2) 8)
  (setq left (* text-width -0.34) right (* text-width 0.34))
  (setq line-index -1)
  (repeat 3
    (setq line-y (* text-height 0.22 line-index))
    (setq p1 (tf-image-point (list left line-y)
               center-x center-y image-cx image-cy scale width height)
          p2 (tf-image-point (list right line-y)
               center-x center-y image-cx image-cy scale width height))
    (vector_image (car p1) (cadr p1) (car p2) (cadr p2) 8)
    (setq line-index (1+ line-index)))
  ;; Shadow and outer frame are drawn behind the primary frame.
  (if shadow-points
    (tf-image-polygon shadow-points center-x center-y image-cx image-cy
                      scale width height 8))
  (if outer-points
    (tf-image-polygon outer-points center-x center-y image-cx image-cy
                      scale width height 8))
  (tf-image-polygon points center-x center-y image-cx image-cy
                    scale width height color)
  (end_image)
)

(defun tf-dialog-number (key fallback / text)
  (setq text (get_tile key))
  (if (or (null text) (= (tf-trim text) ""))
    fallback
    (atof text))
)

(defun tf-dialog-int (key fallback / text)
  (setq text (get_tile key))
  (if (or (null text) (= (tf-trim text) ""))
    fallback
    (atoi text))
)

(defun tf-dialog-style-from-tiles
       (/ shape padding amount matchrot color lw uselayer layer options
        lt lts tc trans bg bgc bgpat bgscale bgangle gradname lock padmode unit-code)
  (setq shape (atoi (get_tile "shape")))
  (setq padding (tf-dialog-number "padding" 0.35))
  (setq amount (tf-dialog-number "amount" 35.0))
  (setq matchrot (if (= (get_tile "matchrot") "1") 1 0))
  (setq color (nth (atoi (get_tile "color")) *tf-color-acis*))
  (if (null color) (setq color 256))
  (setq lw (nth (atoi (get_tile "lw")) *tf-lw-mms*))
  (if (null lw) (setq lw -1.0))
  (setq uselayer (if (= (get_tile "uselayer") "1") 1 0))
  (setq layer (get_tile "layer"))
  (setq padmode (if (= (get_tile "padmode") "1") 1 0)
        unit-code (tf-current-unit-code))
  (setq options *tf-default-options*)
  (setq options (tf-alist-set "PADMODE" padmode options))
  (setq options (tf-alist-set "UNIT" unit-code options))
  (setq options
    (tf-alist-set "PADL" (tf-dialog-number "padl" padding) options))
  (setq options
    (tf-alist-set "PADR" (tf-dialog-number "padr" padding) options))
  (setq options
    (tf-alist-set "PADT" (tf-dialog-number "padt" padding) options))
  (setq options
    (tf-alist-set "PADB" (tf-dialog-number "padb" padding) options))
  (setq options
    (tf-alist-set "DOUBLE" (tf-dialog-number "double" 0.0) options))
  (setq options
    (tf-alist-set "SHADOWX" (tf-dialog-number "shadowx" 0.0) options))
  (setq options
    (tf-alist-set "SHADOWY" (tf-dialog-number "shadowy" 0.0) options))
  (setq lt (get_tile "lt"))
  (if (or (null lt) (= (tf-trim lt) "")) (setq lt "ByLayer"))
  (setq lts (tf-dialog-number "lts" 1.0))
  (setq tc (tf-dialog-int "tc" -1))
  (if (< tc 0) (setq tc -1))
  (if (> tc 16777215) (setq tc 16777215))
  (setq trans (tf-dialog-int "trans" -1))
  (if (< trans 0) (setq trans -1))
  (if (> trans 90) (setq trans 90))
  (setq bg (tf-dialog-int "bg" 0))
  (if (< bg 0) (setq bg 0))
  (if (> bg 4) (setq bg 4))
  (setq bgc (nth (atoi (get_tile "bgc")) *tf-color-acis*))
  (if (null bgc) (setq bgc 7))
  (setq bgpat (tf-trim (get_tile "bgpat")))
  (if (= bgpat "") (setq bgpat "ANSI31"))
  (setq bgscale (tf-dialog-number "bgscale" 1.0))
  (if (<= bgscale 0.0) (setq bgscale 1.0))
  (setq bgangle (tf-dialog-number "bgangle" 0.0))
  (setq gradname (tf-trim (get_tile "gradname")))
  (if (= gradname "") (setq gradname "LINEAR"))
  (setq lock (if (= (get_tile "lock") "1") 1 0))
  (setq options (tf-alist-set "LT" lt options))
  (setq options (tf-alist-set "LTS" lts options))
  (setq options (tf-alist-set "TC" tc options))
  (setq options (tf-alist-set "TRANS" trans options))
  (setq options (tf-alist-set "BG" bg options))
  (setq options (tf-alist-set "BGC" bgc options))
  (setq options (tf-alist-set "BGPAT" bgpat options))
  (setq options (tf-alist-set "BGSCALE" bgscale options))
  (setq options (tf-alist-set "BGANGLE" bgangle options))
  (setq options (tf-alist-set "GRADNAME" gradname options))
  (setq options (tf-alist-set "LOCK" lock options))
  (tf-style-normalize
    (list shape padding amount matchrot color lw uselayer layer options))
)

(defun tf-fill-controls (style / pads mode)
  (setq pads (tf-style-padding style 1.0)
        mode (tf-opt style "PADMODE"))
  (set_tile "padding"
    (tf-num->str
      (if (= mode 1)
        (tf-style-display-absolute style (nth 1 style))
        (nth 1 style))))
  (set_tile "padmode" (if (= mode 1) "1" "0"))
  (set_tile "padl" (tf-num->str (nth 0 pads)))
  (set_tile "padr" (tf-num->str (nth 1 pads)))
  (set_tile "padt" (tf-num->str (nth 2 pads)))
  (set_tile "padb" (tf-num->str (nth 3 pads)))
  (set_tile "amount" (tf-num->str (nth 2 style)))
  (set_tile "matchrot" (if (= (nth 3 style) 1) "1" "0"))
  (set_tile "double"
    (tf-num->str
      (if (= mode 1)
        (tf-style-display-absolute style (tf-opt style "DOUBLE"))
        (tf-opt style "DOUBLE"))))
  (set_tile "shadowx"
    (tf-num->str (tf-style-display-absolute style (tf-opt style "SHADOWX"))))
  (set_tile "shadowy"
    (tf-num->str (tf-style-display-absolute style (tf-opt style "SHADOWY"))))
  (set_tile "lt" (tf-opt style "LT"))
  (set_tile "lts" (tf-num->str (tf-opt style "LTS")))
  (set_tile "tc" (itoa (tf-opt style "TC")))
  (set_tile "trans" (itoa (tf-opt style "TRANS")))
  (set_tile "bg" (itoa (tf-opt style "BG")))
  (set_tile "bgc" (itoa (tf-index-of (tf-opt style "BGC") *tf-color-acis*)))
  (set_tile "bgpat" (tf-opt style "BGPAT"))
  (set_tile "bgscale" (tf-num->str (tf-opt style "BGSCALE")))
  (set_tile "bgangle" (tf-num->str (tf-opt style "BGANGLE")))
  (set_tile "gradname" (tf-opt style "GRADNAME"))
  (set_tile "uselayer" (if (= (nth 6 style) 1) "1" "0"))
  (set_tile "layer" (nth 7 style))
  (mode_tile "layer" (if (= (nth 6 style) 1) 1 0))
  (set_tile "lock" (if (= (tf-opt style "LOCK") 1) "1" "0"))
  (set_tile "autoframe" (if *tf-auto-frame* "1" "0"))
  (set_tile "annorefresh" (if *tf-anno-refresh* "1" "0"))
  (set_tile "extended" (if *tf-extended* "1" "0"))
)

(defun tf-fill-dialog (style selection-count / index)
  (tf-load-presets)
  (start_list "preset")
  (add_list "None")
  (foreach index *tf-preset-names* (add_list index))
  (end_list)
  (set_tile "preset" "0")
  (start_list "shape")
  (foreach index *tf-shape-names* (add_list index))
  (end_list)
  (set_tile "shape" (itoa (nth 0 style)))
  (start_list "color")
  (foreach index *tf-color-names* (add_list index))
  (end_list)
  (set_tile "color" (itoa (tf-index-of (nth 4 style) *tf-color-acis*)))
  (start_list "lw")
  (foreach index *tf-lw-names* (add_list index))
  (end_list)
  (set_tile "lw" (itoa (tf-index-of (nth 5 style) *tf-lw-mms*)))
  (start_list "bg")
  (foreach index *tf-bg-names* (add_list index))
  (end_list)
  (start_list "bgc")
  (foreach index *tf-color-names* (add_list index))
  (end_list)
  (tf-fill-controls style)
  (set_tile "status"
    (strcat (itoa selection-count)
            " object(s) selected. Units: " (tf-unit-description)
            ". Preview and options update live."))
  (set_tile "sample" (strcat "Selected: " (tf-short-text *tf-preview-text*)))
)

(defun tf-dialog-preview ()
  (setq *tf-preview-style* (tf-dialog-style-from-tiles))
  (tf-preview *tf-preview-style*)
)

(defun tf-dialog-set-padding (/ value)
  (setq value (get_tile "padding"))
  (set_tile "padl" value)
  (set_tile "padr" value)
  (set_tile "padt" value)
  (set_tile "padb" value)
  (tf-dialog-preview)
)

(defun tf-dialog-toggle-layer (/ use-layer)
  (setq use-layer (get_tile "uselayer"))
  (mode_tile "layer" (if (= use-layer "1") 1 0))
  (tf-dialog-preview)
)

(defun tf-dialog-load-preset (/ index style)
  (setq index (atoi (get_tile "preset")))
  (if (> index 0)
    (progn
      (setq style (nth (1- index) *tf-preset-styles*))
      (if style
        (progn
          (setq *tf-preview-style* style)
          (tf-fill-controls style)
          (set_tile "preset" (itoa index))
          (set_tile "status"
            (strcat "Preset loaded: " (nth (1- index) *tf-preset-names*)))
          (tf-preview style)))))
)

(defun tf-dialog-stash (code)
  (setq *tf-style* (tf-dialog-style-from-tiles))
  (done_dialog code)
)

(defun tf-dialog-accept ()
  (tf-dialog-stash 1)
)

(defun tf-dialog-default ()
  (setq *tf-style* (tf-dialog-style-from-tiles))
  (if (tf-drawing-default-set *tf-style*)
    (set_tile "status" "Current settings saved as the drawing default.")
    (set_tile "status" "Could not save the drawing default."))
)

(defun tf-dialog-save-preset (style / name)
  (setq name (getstring T "\nPreset name: "))
  (if (/= (tf-trim name) "")
    (progn
      (tf-preset-add name style)
      (princ (strcat "\nEncase: preset saved: " (tf-trim name)))))
  (princ)
)

(defun tf-dialog-once (style selection-count path / dialog-id result)
  (setq dialog-id (load_dialog (tf-slash-path path)))
  (if (or (null dialog-id) (< dialog-id 0))
    nil
    (if (not (new_dialog "textframer" dialog-id))
      (progn
        (unload_dialog dialog-id)
        nil)
      (progn
        (tf-fill-dialog style selection-count)
        (action_tile "preset" "(tf-dialog-load-preset)")
        (action_tile "shape" "(tf-dialog-preview)")
        (action_tile "padding" "(tf-dialog-set-padding)")
        (action_tile "padmode" "(tf-dialog-preview)")
        (action_tile "padl" "(tf-dialog-preview)")
        (action_tile "padr" "(tf-dialog-preview)")
        (action_tile "padt" "(tf-dialog-preview)")
        (action_tile "padb" "(tf-dialog-preview)")
        (action_tile "amount" "(tf-dialog-preview)")
        (action_tile "matchrot" "(tf-dialog-preview)")
        (action_tile "color" "(tf-dialog-preview)")
        (action_tile "lw" "(tf-dialog-preview)")
        (action_tile "lt" "(tf-dialog-preview)")
        (action_tile "lts" "(tf-dialog-preview)")
        (action_tile "tc" "(tf-dialog-preview)")
        (action_tile "trans" "(tf-dialog-preview)")
        (action_tile "double" "(tf-dialog-preview)")
        (action_tile "shadowx" "(tf-dialog-preview)")
        (action_tile "shadowy" "(tf-dialog-preview)")
        (action_tile "bg" "(tf-dialog-preview)")
        (action_tile "bgc" "(tf-dialog-preview)")
        (action_tile "bgpat" "(tf-dialog-preview)")
        (action_tile "bgscale" "(tf-dialog-preview)")
        (action_tile "bgangle" "(tf-dialog-preview)")
        (action_tile "gradname" "(tf-dialog-preview)")
        (action_tile "uselayer" "(tf-dialog-toggle-layer)")
        (action_tile "layer" "(tf-dialog-preview)")
        (action_tile "lock" "(tf-dialog-preview)")
        (action_tile "autoframe" "(tf-dialog-preview)")
        (action_tile "annorefresh" "(tf-dialog-preview)")
        (action_tile "extended" "(tf-dialog-preview)")
        (action_tile "default" "(tf-dialog-default)")
        (action_tile "presetsave" "(tf-dialog-stash 4)")
        (action_tile "manager" "(tf-dialog-stash 2)")
        (action_tile "help" "(tf-dialog-stash 3)")
        (action_tile "accept" "(tf-dialog-accept)")
        (action_tile "cancel" "(done_dialog 0)")
        (if *tf-in-manager* (mode_tile "manager" 1))
        (tf-dialog-preview)
        (setq result (start_dialog))
        (unload_dialog dialog-id)
        result)))
)

(defun tf-show-help ()
  (princ "\n\nEncase commands:")
  (foreach line
    '("  ENCASE / TEXTFRAME        Frame selected text with the options dialog."
      "  TEXTFRAMEALL              Frame all supported text in a space or layout."
      "  TEXTFRAMEFAST             Frame selection or current space without a dialog."
      "  TEXTFRAMEOBJECT           Frame any selected CAD objects (lines, arcs, circles, blocks, ...)."
      "  TEXTFRAMEGROUP            Group two or more texts under one shared frame."
      "  TEXTFRAMEUNGROUP          Split a group back into individual frames."
      "  TEXTFRAMEREMOVE           Remove frames from selected objects."
      "  TEXTFRAMEREMOVEALL        Remove frames from a space or all layouts."
      "  TEXTFRAMERELOAD           Refresh linked frames in the current space."
      "  TEXTFRAMERELOADALL        Refresh linked frames in every layout."
      "  TEXTFRAMECLEAN            Delete orphan frames and repair broken links."
      "  TEXTFRAMERESTYLE          Apply a new style to framed objects."
      "  TEXTFRAMEMATCH            Copy a frame style from one object to others."
      "  TEXTFRAMEHIDE / SHOW      Hide or show all frames."
      "  TEXTFRAMETOGGLE           Toggle frame visibility."
      "  TEXTFRAMEAUTO             Toggle auto-framing of new text."
      "  TEXTFRAMEAUTORULE / RULES Add, list, delete, or clear layer/style auto-frame rules."
      "  TEXTFRAMEANNO             Toggle refresh on annotation scale changes."
      "  TEXTFRAMEEXTENDED         Toggle tables, multileaders, and blocks."
      "  TEXTFRAMEPRESET           Save, load, delete, list, or apply style presets."
      "  TEXTFRAMEPRESETAPPLY      Apply a saved preset without opening the dialog."
      "  TEXTFRAMEDEFAULT          Save, clear, or use the drawing default."
      "  TEXTFRAMEMANAGER          Browse, select, restyle, repair, or remove frames."
      "  TEXTFRAMEBATCH            Frame all text in every layout."
      "  TEXTFRAMEDIAG             Print units, style, links, reactors, and update status."
      "  TEXTFRAMEUPDATE           Check, apply, or configure plugin updates."
      "  TEXTFRAMESTATUS           Print the current settings and counts."
      "  TEXTFRAMERUNLOAD          Remove the LISP reactors only.")
    (princ (strcat "\n" line)))
  (princ "\n  Shapes: Rectangle, Rounded rectangle, Chamfered rectangle, Pill, Ellipse, Circle, Tag, Cloud, Callout.")
  (princ)
)

(defun tf-show-dialog (style selection-count / path code result)
  (tf-load-presets)
  (setq path (tf-ensure-dcl))
  (if (null path)
    (progn
      (princ "\nEncase: cannot write the DCL file.")
      nil)
    (progn
      (setq code 1 result nil)
      (while (and code (/= code 0))
        (setq *tf-style* (tf-style-normalize style))
        (setq code (tf-dialog-once style selection-count path))
        (cond
          ((null code) (setq code 0 result nil))
          ((= code 1) (setq result t code 0))
          ((= code 0) (setq result nil))
          ((= code 2)
           (setq *tf-in-manager* t)
           (tf-show-manager)
           (setq *tf-in-manager* nil)
           (setq style *tf-style*))
          ((= code 3)
           (tf-show-help)
           (setq style *tf-style*))
          ((= code 4)
           (tf-dialog-save-preset *tf-style*)
           (setq style *tf-style*))
          (t (setq code 0 result nil))))
      result))
)

;;; ---------------------------------------------------------------------------
;;; Frame manager
;;; ---------------------------------------------------------------------------
(defun tf-manager-label (entity style space / target shape handle)
  (setq handle (cdr (assoc 5 (entget entity))))
  (setq target (tf-read-target entity (entget entity)))
  (setq shape (nth (nth 0 style) *tf-shape-names*))
  (strcat (if handle handle "?")
          "  " (tf-short-text (if target (car target) "?"))
          "  <" (if shape shape "?") ">"
          (if (and space (/= space "")) (strcat "  [" space "]") ""))
)

(defun tf-manager-collect (/ targets result link data)
  (setq targets
    (if *tf-manager-all*
      (tf-framed-all-targets)
      (tf-framed-targets-in-current)))
  (setq result nil)
  (foreach entity targets
    (setq link (tf-read-style entity))
    (if link
      (progn
        (setq data (entget entity))
        (setq result
          (cons (list (cdr (assoc 5 data)) entity (nth 1 link)
                      (cdr (assoc 410 data)))
                result)))))
  (reverse result)
)

(defun tf-manager-fill (/ row)
  (setq *tf-manager-rows* (tf-manager-collect))
  (start_list "frames")
  (foreach row *tf-manager-rows*
    (add_list (tf-manager-label (nth 1 row) (nth 2 row) (nth 3 row))))
  (end_list)
  (if (>= *tf-manager-index* (length *tf-manager-rows*))
    (setq *tf-manager-index* (max 0 (1- (length *tf-manager-rows*)))))
  (if (< *tf-manager-index* 0) (setq *tf-manager-index* 0))
  (if *tf-manager-rows*
    (set_tile "frames" (itoa *tf-manager-index*)))
  (set_tile "mstatus"
    (strcat (if *tf-manager-all* "All layouts" "Current space")
            " - " (itoa (length *tf-manager-rows*)) " framed object(s)."
            (if *tf-manager-message*
              (strcat "  " *tf-manager-message*)
              "")))
  (setq *tf-manager-message* nil)
)

(defun tf-manager-row (/ row)
  (setq row nil)
  (if (and (>= *tf-manager-index* 0)
           (< *tf-manager-index* (length *tf-manager-rows*)))
    (setq row (nth *tf-manager-index* *tf-manager-rows*)))
  row
)

(defun tf-manager-select (/ row)
  (setq row (tf-manager-row))
  (if row
    (progn
      (sssetfirst nil (ssadd (nth 1 row)))
      (setq *tf-manager-message* (strcat "Selected " (nth 0 row) "."))))
)

(defun tf-manager-edit (/ row style result)
  (setq row (tf-manager-row))
  (if row
    (progn
      (setq style (nth 2 row))
      (setq *tf-in-manager* t)
      (setq result (tf-show-dialog style 1))
      (setq *tf-in-manager* nil)
      (if result
        (progn
          (tf-undo-start)
          (setq *tf-busy* t)
          (tf-manual-clear (tf-group-effective-entity (nth 1 row)))
          (setq result
            (vl-catch-all-apply 'tf-apply-frame
              (list (nth 1 row) *tf-style*)))
          (setq *tf-busy* nil)
          (tf-undo-end)
          (if (and result (not (vl-catch-all-error-p result)))
            (setq *tf-manager-message* "Frame style updated.")
            (setq *tf-manager-message* "Could not update the frame style."))
          (tf-save-settings *tf-style*)))))
)

(defun tf-manager-refresh-row (/ row result)
  (setq row (tf-manager-row))
  (if row
    (progn
      (setq *tf-busy* t)
      (setq result
        (vl-catch-all-apply 'tf-refresh-text (list (nth 1 row))))
      (setq *tf-busy* nil)
      (if (and result (not (vl-catch-all-error-p result))
               (not (eq result 'no-link)))
        (setq *tf-manager-message* "Frame refreshed.")
        (setq *tf-manager-message* "Could not refresh the frame."))))
)

(defun tf-manager-remove-row (/ row result)
  (setq row (tf-manager-row))
  (if row
    (progn
      (tf-undo-start)
      (setq *tf-busy* t)
      (setq result
        (vl-catch-all-apply 'tf-remove-text-frame (list (nth 1 row))))
      (setq *tf-busy* nil)
      (tf-undo-end)
      (if (eq result t)
        (progn
          (vl-catch-all-apply 'tf-detach-reactor (list (nth 1 row)))
          (setq *tf-manager-message* "Frame removed."))
        (setq *tf-manager-message* "Could not remove the frame."))))
)

(defun tf-manager-dialog (/ path dialog-id result)
  (setq path (tf-ensure-dcl))
  (if (null path)
    nil
    (progn
      (setq dialog-id (load_dialog (tf-slash-path path)))
      (if (or (null dialog-id) (< dialog-id 0))
        nil
        (if (not (new_dialog "textframemgr" dialog-id))
          (progn
            (unload_dialog dialog-id)
            nil)
          (progn
            (tf-manager-fill)
            (action_tile "frames" "(setq *tf-manager-index* (atoi (get_tile \"frames\")))")
            (action_tile "select" "(progn (setq *tf-manager-index* (atoi (get_tile \"frames\"))) (done_dialog 2))")
            (action_tile "edit" "(progn (setq *tf-manager-index* (atoi (get_tile \"frames\"))) (done_dialog 3))")
            (action_tile "refresh" "(progn (setq *tf-manager-index* (atoi (get_tile \"frames\"))) (done_dialog 4))")
            (action_tile "remove" "(progn (setq *tf-manager-index* (atoi (get_tile \"frames\"))) (done_dialog 5))")
            (action_tile "scope" "(done_dialog 6)")
            (action_tile "close" "(done_dialog 1)")
            (setq result (start_dialog))
            (unload_dialog dialog-id)
            result)))))
)

(defun tf-show-manager (/ code)
  (tf-load-settings)
  (setq *tf-manager-index* 0
        *tf-manager-message* nil
        code 2)
  (while (and code (/= code 0) (/= code 1))
    (setq code (tf-manager-dialog))
    (cond
      ((null code) (setq code 0))
      ((= code 2) (tf-manager-select))
      ((= code 3) (tf-manager-edit))
      ((= code 4) (tf-manager-refresh-row))
      ((= code 5) (tf-manager-remove-row))
      ((= code 6) (setq *tf-manager-all* (not *tf-manager-all*)))))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Undo marks
;;; ---------------------------------------------------------------------------
(defun tf-undo-start (/ document application)
  (setq application (vl-catch-all-apply 'vlax-get-acad-object '()))
  (if (not (vl-catch-all-error-p application))
    (progn
      (setq document (vl-catch-all-apply 'vla-get-ActiveDocument (list application)))
      (if (not (vl-catch-all-error-p document))
        (vl-catch-all-apply 'vla-StartUndoMark (list document)))))
)

(defun tf-undo-end (/ document application)
  (setq application (vl-catch-all-apply 'vlax-get-acad-object '()))
  (if (not (vl-catch-all-error-p application))
    (progn
      (setq document (vl-catch-all-apply 'vla-get-ActiveDocument (list application)))
      (if (not (vl-catch-all-error-p document))
        (vl-catch-all-apply 'vla-EndUndoMark (list document)))))
)

;;; ---------------------------------------------------------------------------
;;; Updates (built-in channel or custom source; staged updates await Apply)
;;; ---------------------------------------------------------------------------
(defun tf-text-blank-p (text)
  (or (null text) (not (tf-text-p text)) (= (tf-trim text) ""))
)

(defun tf-line-list (text / result current code line)
  (setq result nil current nil)
  (if (tf-text-p text)
    (foreach code (vl-string->list text)
      (cond
        ((= code 13) nil)
        ((= code 10)
         (setq line (if current (vl-list->string (reverse current)) "")
               result (cons line result)
               current nil))
        (t (setq current (cons code current))))))
  (if current
    (setq result (cons (vl-list->string (reverse current)) result)))
  (reverse result)
)

(defun tf-version-valid-p (text / ok index code)
  (if (tf-text-p text)
    (progn
      (setq text (tf-trim text)
            ok (> (strlen text) 0)
            index 1)
      (while (and ok (<= index (strlen text)))
        (setq code (ascii (substr text index 1)))
        (if (not (or (and (>= code 48) (<= code 57)) (= code 46)))
          (setq ok nil))
        (setq index (1+ index)))
      (if (and ok (or (= (substr text 1 1) ".")
                      (= (substr text (strlen text) 1) ".")
                      (vl-string-search ".." text)))
        (setq ok nil))
      ok)
    nil)
)

(defun tf-version-compare (a b / pa pb va vb cmp)
  (setq pa (tf-split (tf-trim a) 46)
        pb (tf-split (tf-trim b) 46)
        cmp 0)
  (while (and (= cmp 0) (or pa pb))
    (setq va (if pa (atoi (car pa)) 0)
          vb (if pb (atoi (car pb)) 0))
    (cond
      ((> va vb) (setq cmp 1))
      ((< va vb) (setq cmp -1)))
    (setq pa (cdr pa) pb (cdr pb)))
  cmp
)

(defun tf-manifest-get (content key / prefix result line)
  (setq prefix (strcase key) result nil)
  (foreach line (tf-line-list content)
    (if (null result)
      (progn
        (setq line (tf-trim line))
        (if (and (> (strlen line) (strlen prefix))
                 (equal (substr (strcase line) 1 (strlen prefix)) prefix)
                 (= (substr line (1+ (strlen prefix)) 1) "="))
          (setq result (tf-trim (substr line (+ (strlen prefix) 2))))))))
  (if (= result "") nil result)
)

(defun tf-update-version-from-content (content / marker start end value line text)
  (setq value nil)
  (if (tf-text-p content)
    (progn
      ;; The LISP source declares *tf-build* with its version string.
      (setq marker (vl-string-search "*tf-build*" content))
      (if marker
        (progn
          (setq start (vl-string-search "\"" content marker))
          (if start
            (progn
              (setq start (1+ start)
                    end (vl-string-search "\"" (substr content start)))
              (if (and end (> end 0))
                (setq value (tf-trim (substr content start end))))))))
      ;; Otherwise read Version= from a manifest or a short first line.
      (if (or (null value) (not (tf-version-valid-p value)))
        (progn
          (setq value nil)
          (foreach line (tf-line-list content)
            (if (null value)
              (progn
                (setq text (tf-trim line))
                (if (and (> (strlen text) 8)
                         (equal (substr (strcase text) 1 8) "VERSION="))
                  (progn
                    (setq text (tf-trim (substr text 9)))
                    (if (tf-version-valid-p text)
                      (setq value text)))))))
          (if (null value)
            (foreach line (tf-line-list content)
              (if (null value)
                (progn
                  (setq text (tf-trim line))
                  (if (tf-version-valid-p text)
                    (setq value text))))))))))
  value
)

(defun tf-update-lisp-p (content)
  (and (tf-text-p content)
       (vl-string-search "*tf-build*" content)
       (vl-string-search "(defun c:TEXTFRAME" content)
       t)
)

(defun tf-lisp-balanced-p (text / depth in-string escape in-comment code valid)
  (if (not (tf-text-p text))
    nil
    (progn
      (setq depth 0 in-string nil escape nil in-comment nil valid t)
      (foreach code (vl-string->list text)
        (if valid
          (cond
            (in-comment
             (if (or (= code 10) (= code 13))
               (setq in-comment nil)))
            (in-string
             (cond
               (escape (setq escape nil))
               ((= code 92) (setq escape t))
               ((= code 34) (setq in-string nil))))
            ((= code 59) (setq in-comment t))
            ((= code 34) (setq in-string t))
            ((= code 40) (setq depth (1+ depth)))
            ((= code 41)
             (setq depth (1- depth))
             (if (< depth 0) (setq valid nil))))))
      (and valid (= depth 0) (not in-string))))
)

(defun tf-read-text-file (path / file line result)
  (setq result nil)
  (if (not (tf-text-blank-p path))
    (progn
      (setq file (vl-catch-all-apply 'open (list path "r")))
      (if (and file (not (vl-catch-all-error-p file)))
        (progn
          (while (setq line (read-line file))
            (setq result (cons line result)))
          (close file)
          (tf-join (reverse result) "\n")))))
)

(defun tf-com-property (object name / value)
  (setq value (vl-catch-all-apply 'vlax-get (list object name)))
  (if (vl-catch-all-error-p value) nil value)
)

(defun tf-http-get (url / progid object result status text)
  (setq result nil)
  (if (tf-text-blank-p url)
    (setq *tf-update-message* "No update source is configured.")
    (progn
      (foreach progid
               '("WinHttp.WinHttpRequest.5.1"
                 "MSXML2.ServerXMLHTTP.6.0"
                 "MSXML2.XMLHTTP")
        (if (null result)
          (progn
            (setq object (vl-catch-all-apply 'vlax-create-object (list progid)))
            (if (and object (not (vl-catch-all-error-p object)))
              (progn
                (vl-catch-all-apply 'vlax-invoke-method
                  (list object 'SetTimeouts 4000 4000 6000 8000))
                (vl-catch-all-apply 'vlax-invoke-method
                  (list object 'Open "GET" url :vlax-false))
                (vl-catch-all-apply 'vlax-invoke-method
                  (list object 'SetRequestHeader "User-Agent" "Encase"))
                (setq status
                  (vl-catch-all-apply 'vlax-invoke-method (list object 'Send)))
                (if (not (vl-catch-all-error-p status))
                  (progn
                    (setq status (tf-com-property object 'Status))
                    (if (null status)
                      (setq status (tf-com-property object 'status)))
                    (if (and (numberp status)
                             (>= status 200) (< status 300))
                      (progn
                        (setq text (tf-com-property object 'ResponseText))
                        (if (null text)
                          (setq text (tf-com-property object 'responseText)))
                        (setq text (tf-variant-value text))
                        (if (and (tf-text-p text) (> (strlen text) 0))
                          (setq result text))))))
                (vl-catch-all-apply 'vlax-release-object (list object))
                (setq object nil))))))
      (if (null result)
        (setq *tf-update-message* "Could not read the update source."))))
  result
)

(defun tf-update-fetch (source / trimmed upper)
  (setq trimmed (tf-trim source)
        upper (strcase trimmed))
  (if (or (wcmatch upper "HTTP://*") (wcmatch upper "HTTPS://*"))
    (tf-http-get trimmed)
    (progn
      (setq trimmed (tf-read-text-file trimmed))
      (if (null trimmed)
        (setq *tf-update-message* "Could not read the update source."))
      trimmed))
)

(defun tf-update-feed-raw (/ feed)
  (setq feed (tf-trim (if (tf-text-p *tf-update-feed*) *tf-update-feed* "")))
  (if (= feed "") *tf-update-default-feed* feed)
)

(defun tf-update-feed-disabled-p (/ feed)
  (setq feed (strcase (tf-update-feed-raw)))
  (member feed '("NONE" "-" "CLEAR"))
)

(defun tf-update-feed-effective (/ feed)
  (setq feed (tf-update-feed-raw))
  (if (tf-update-feed-disabled-p) "" feed)
)

(defun tf-update-feed-display (/ feed)
  (setq feed (tf-update-feed-raw))
  (cond
    ((tf-update-feed-disabled-p) "(disabled)")
    ((equal (strcase feed) (strcase *tf-update-default-feed*))
     *tf-update-channel-name*)
    (t feed)
  )
)

(defun tf-update-check (/ feed content remote url payload)
  (setq *tf-update-message* nil)
  (setq feed (tf-update-feed-effective))
  (if (= feed "")
    (progn
      (setq *tf-update-message*
        "Update checks are disabled. Use TEXTFRAMEUPDATE Feed to set a source.")
      nil)
    (progn
      (setq content (tf-update-fetch feed))
      (if (null content)
        nil
        (progn
          ;; A feed may be the LISP file itself or a small manifest with
          ;; Version= and URL= lines pointing at the LISP file.
          (setq remote (tf-update-version-from-content content)
                url (tf-manifest-get content "URL"))
          (if (null url)
            (setq url (tf-manifest-get content "PAYLOAD")))
          (if (and url (not (tf-update-lisp-p content)))
            (progn
              (setq payload (tf-update-fetch url))
              (if payload
                (setq content payload
                      remote (tf-update-version-from-content content)))))
          (cond
            ((or (null content) (null remote) (not (tf-version-valid-p remote)))
             (if (null *tf-update-message*)
               (setq *tf-update-message*
                 "The update source did not report a valid build number."))
             (setq *tf-update-staged* nil)
             nil)
            ((<= (tf-version-compare remote *tf-build*) 0)
             (setq *tf-update-staged* nil
                   *tf-update-message*
                     (strcat "Encase is up to date (build " *tf-build* ")."))
             nil)
            ((not (tf-update-lisp-p content))
             (setq *tf-update-staged* nil
                   *tf-update-message*
                     "The update source did not return a readable Encase LISP file.")
             nil)
            ((not (tf-lisp-balanced-p content))
             (setq *tf-update-staged* nil
                   *tf-update-message*
                     "The update source returned an incomplete Encase LISP file.")
             nil)
            (t
             (setq *tf-update-staged* (cons remote content)
                   *tf-update-message*
                     (strcat "Update " remote " is ready to apply (current build "
                             *tf-build* "). Run TEXTFRAMEUPDATE Apply."))
             t)))))))

(defun tf-update-target-path (/ target)
  (setq target (tf-trim (if (tf-text-p *tf-update-target*) *tf-update-target* "")))
  (cond
    ((= target "") (findfile "TextFramer.lsp"))
    ((or (tf-trailing-slash-p target) (vl-file-directory-p target))
     (strcat target (if (tf-trailing-slash-p target) "" "\\") "TextFramer.lsp"))
    (t target))
)

(defun tf-update-write-lines (path content / file ok)
  (setq file (open path "w"))
  (if file
    (progn
      (foreach line (tf-line-list content)
        (write-line line file))
      (close file)
      t)
    nil)
)

(defun tf-update-apply (/ staged version content target backup tmp dir existed ok)
  (setq staged *tf-update-staged*)
  (if (null staged)
    (progn
      (tf-update-check)
      (setq staged *tf-update-staged*)))
  (if (null staged)
    nil
    (progn
      (setq version (car staged)
            content (cdr staged)
            target (tf-update-target-path))
      (if (tf-text-blank-p target)
        (progn
          (setq *tf-update-message*
            "No update target is configured. Use TEXTFRAMEUPDATE Target.")
          nil)
        (progn
          (setq dir (vl-filename-directory target)
                backup (strcat target ".bak")
                tmp (strcat target ".new"))
          (if (and dir (/= dir "") (not (vl-file-directory-p dir)))
            (progn
              (setq *tf-update-message* "The update target folder does not exist.")
              nil)
            (progn
              (setq ok (vl-catch-all-apply 'tf-update-write-lines (list tmp content)))
              (if (or (vl-catch-all-error-p ok) (null ok))
                (progn
                  (vl-catch-all-apply 'vl-file-delete (list tmp))
                  (setq *tf-update-message* "Could not write the downloaded update.")
                  nil)
                (progn
                  (setq existed (if (findfile target) t nil))
                  (if existed
                    (progn
                      (if (findfile backup)
                        (vl-catch-all-apply 'vl-file-delete (list backup)))
                      (setq ok (vl-catch-all-apply 'vl-file-copy
                                                   (list target backup)))
                      (if (or (vl-catch-all-error-p ok) (null ok))
                        (setq ok nil))))
                  (if (and existed (null ok))
                    (progn
                      (vl-catch-all-apply 'vl-file-delete (list tmp))
                      (setq *tf-update-message*
                        "Could not back up the current update target.")
                      nil)
                    (progn
                      (if existed
                        (vl-catch-all-apply 'vl-file-delete (list target)))
                      (setq ok (vl-catch-all-apply 'vl-file-rename (list tmp target)))
                      (if (or (vl-catch-all-error-p ok) (null ok))
                        (progn
                          (vl-catch-all-apply 'vl-file-delete (list tmp))
                          (if existed
                            (vl-catch-all-apply 'vl-file-copy
                                                (list backup target)))
                          (setq *tf-update-message*
                            "Could not replace the update target file. The previous file was kept.")
                          nil)
                        (progn
                          (setq *tf-update-staged* nil
                                *tf-update-message*
                                  (strcat "Update " version " written to " target
                                          ". Run TEXTFRAMERUNLOAD, reload the LISP file, then run TEXTFRAMERELOAD."))
                          t))))))))))))
)

(defun tf-update-status (/ target)
  (setq target (tf-update-target-path))
  (princ (strcat "\nEncase update status (build " *tf-build* "):"))
  (princ (strcat "\n  Update source: " (tf-update-feed-display)))
  (princ (strcat "\n  Target file: "
                 (if (tf-text-blank-p target) "(not set)" target)))
  (princ (strcat "\n  Check at load: " (if *tf-update-auto* "ON" "OFF")))
  (if *tf-update-staged*
    (princ (strcat "\n  Staged update: " (car *tf-update-staged*)
                   " (run TEXTFRAMEUPDATE Apply)"))
    (princ "\n  Staged update: none"))
  (if (tf-text-p *tf-update-message*)
    (princ (strcat "\n  Last result: " *tf-update-message*)))
  (princ)
)

(defun tf-update-bootstrap (/ result)
  (if (and *tf-update-auto* (not (tf-text-blank-p (tf-update-feed-effective))))
    (progn
      (setq result (vl-catch-all-apply 'tf-update-check '()))
      (if (and (not (vl-catch-all-error-p result)) *tf-update-staged*)
        (princ (strcat "\nEncase: update " (car *tf-update-staged*)
                       " is available (current build " *tf-build*
                       "). Run TEXTFRAMEUPDATE Apply.")))))
  nil
)

;;; ---------------------------------------------------------------------------
;;; Commands
;;; ---------------------------------------------------------------------------
(defun c:TEXTFRAMEUPDATE (/ keyword value path)
  (tf-load-settings)
  (initget "Check Apply Status Feed Target Auto")
  (setq keyword
    (getkword "\nEncase update [Check/Apply/Status/Feed/Target/Auto] <Status>: "))
  (if (null keyword) (setq keyword "Status"))
  (cond
    ((= keyword "Check")
     (tf-update-check)
     (if (tf-text-p *tf-update-message*)
       (princ (strcat "\nEncase: " *tf-update-message*)))
     (princ))
    ((= keyword "Apply")
     (tf-update-apply)
     (if (tf-text-p *tf-update-message*)
       (princ (strcat "\nEncase: " *tf-update-message*)))
     (princ))
    ((= keyword "Status")
     (tf-update-status))
    ((= keyword "Feed")
     (setq value
       (getstring T
         (strcat "\nUpdate source URL or file <"
                 (tf-update-feed-display)
                 "> (NONE to disable, DEFAULT for built-in): ")))
     (setq value (tf-trim value))
     (cond
       ((= value "")
        (princ "\nEncase: update source unchanged."))
       ((member (strcase value) '("NONE" "-" "CLEAR"))
        (setq *tf-update-feed* "NONE" *tf-update-staged* nil)
        (tf-save-settings *tf-style*)
        (princ "\nEncase: update source disabled."))
       ((member (strcase value) '("DEFAULT" "BUILTIN" "BUILT-IN"))
        (setq *tf-update-feed* *tf-update-default-feed*
              *tf-update-staged* nil)
        (tf-save-settings *tf-style*)
        (princ "\nEncase: built-in update channel restored."))
       (t
        (setq *tf-update-feed* value *tf-update-staged* nil)
        (tf-save-settings *tf-style*)
        (princ "\nEncase: update source saved."))))
    ((= keyword "Target")
     (setq path (tf-update-target-path))
     (setq value
       (getstring T
         (strcat "\nUpdate target file"
                 (if (tf-text-blank-p path) "" (strcat " <" path ">"))
                 " (type NONE to clear): ")))
     (setq value (tf-trim value))
     (cond
       ((= value "")
        (princ "\nEncase: update target unchanged."))
       ((member (strcase value) '("NONE" "-" "CLEAR"))
        (setq *tf-update-target* "")
        (tf-save-settings *tf-style*)
        (princ "\nEncase: update target cleared."))
       (t
        (if (vl-file-directory-p value)
          (setq value (strcat value "\\TextFramer.lsp")))
        (setq *tf-update-target* value)
        (tf-save-settings *tf-style*)
        (princ (strcat "\nEncase: update target saved: " value)))))
    ((= keyword "Auto")
     (initget "On Off Toggle")
     (setq value
       (getkword
         (strcat "\nCheck for updates when Encase loads [On/Off/Toggle] <"
                 (if *tf-update-auto* "On" "Off") ">: ")))
     (cond
       ((= value "On") (setq *tf-update-auto* t))
       ((= value "Off") (setq *tf-update-auto* nil))
       (t (setq *tf-update-auto* (not *tf-update-auto*))))
     (tf-save-settings *tf-style*)
     (princ (strcat "\nEncase: update check at load is "
                    (if *tf-update-auto* "ON" "OFF") "."))))
  (princ)
)

(defun tf-count-marked-reactors (type / count reactor)
  (setq count 0)
  (foreach reactor (tf-reactor-objects type)
    (if (tf-reactor-marker-p (vlr-data reactor))
      (setq count (1+ count))))
  count
)

(defun tf-space-diagnostics (space / linked orphans missing entity owner parts
                                    handle text link frame)
  (setq linked 0 orphans 0 missing 0)
  ;; Linked targets, including group primaries and arbitrary framed objects.
  (foreach entity (tf-linked-entities-in-space space)
    (setq link (tf-read-style entity))
    (if link
      (progn
        (setq linked (1+ linked)
              frame (handent (car link)))
        (if (or (null frame)
                (tf-erased-p frame)
                (not (tf-owned-frame frame (cdr (assoc 5 (entget entity))))))
          (setq missing (1+ missing))))))
  ;; Frames whose owner text is gone or no longer points back at the frame.
  (foreach entity (tf-frame-entities-in-space space)
    (setq owner (tf-read-xdata-string entity *tf-frame-app*))
    (if owner
      (progn
        (setq parts (tf-owner-prefix-and-handle owner)
              handle (cadr parts))
        (if (and (= (car parts) "F1") handle)
          (progn
            (setq text (handent handle))
            (if (or (null text) (tf-erased-p text))
              (setq orphans (1+ orphans))
              (progn
                (setq link (tf-read-style text))
                (if (or (null link)
                        (not (equal (strcase (car link))
                                    (strcase (cdr (assoc 5 (entget entity)))))))
                  (setq orphans (1+ orphans))))))))))
  (list linked orphans missing)
)

(defun tf-frameable-object-p (entity / data)
  (if (and entity (not (tf-erased-p entity)) (setq data (entget entity)))
    (and (null (tf-read-xdata-string entity *tf-frame-app*))
         (tf-read-target entity data)
         t)
    nil)
)

(defun c:TEXTFRAMEDIAG (/ style target path object-count editor-count sysvar-count
                           linked-total orphan-total missing-total result space
                           feed-on)
  (tf-load-settings)
  (tf-load-presets)
  (setq style *tf-style*)
  (princ (strcat "\nEncase diagnostics (build " *tf-build* "):"))
  (princ (strcat "\n  Units: " (tf-unit-description)
                 "  Active space: " (tf-active-space)))
  (princ (strcat "\n  Style: " (nth (nth 0 style) *tf-shape-names*)
                 "  Padding: " (tf-num->str (nth 1 style))
                 "  Background: " (nth (tf-opt style "BG") *tf-bg-names*)
                 "  Layer: " (nth 7 style)))
  (setq linked-total 0 orphan-total 0 missing-total 0)
  (foreach space (tf-layout-names)
    (setq result (tf-space-diagnostics space))
    (setq linked-total (+ linked-total (car result))
          orphan-total (+ orphan-total (cadr result))
          missing-total (+ missing-total (caddr result)))
    (princ (strcat "\n  " space ": " (itoa (car result)) " linked, "
                   (itoa (caddr result)) " missing frame(s), "
                   (itoa (cadr result)) " orphan frame(s)")))
  (setq object-count (tf-count-marked-reactors :vlr-object-reactor)
        editor-count (tf-count-marked-reactors :vlr-editor-reactor)
        sysvar-count (tf-count-marked-reactors :vlr-sysvar-reactor))
  (princ (strcat "\n  Totals: " (itoa linked-total) " linked, "
                 (itoa missing-total) " missing frame(s), "
                 (itoa orphan-total) " orphan frame(s)"))
  (princ (strcat "\n  Reactors: " (itoa object-count) " object, "
                 (itoa editor-count) " editor, "
                 (itoa sysvar-count) " sysvar"))
  (princ (strcat "\n  Presets: " (itoa (length *tf-preset-names*))
                 "  Auto-frame rules: " (itoa (length *tf-auto-rules*))))
  (princ (strcat "\n  Auto-frame new text: " (if *tf-auto-frame* "ON" "OFF")
                 "  Annotation refresh: " (if *tf-anno-refresh* "ON" "OFF")
                 "  Extended targets: " (if *tf-extended* "ON" "OFF")
                 "  Frames hidden: " (if *tf-frames-hidden* "ON" "OFF")))
  (princ (strcat "\n  Update source: " (tf-update-feed-display)
                 "  Update check at load: " (if *tf-update-auto* "ON" "OFF")
                 "  Staged update: "
                 (if *tf-update-staged* (car *tf-update-staged*) "none")))
  (if (tf-text-p *tf-update-message*)
    (princ (strcat "\n  Update result: " *tf-update-message*)))
  (princ)
)

(defun c:TEXTFRAMEOBJECT (/ selection entities targets entity result)
  (tf-load-settings)
  (setq selection (ssget))
  (if (null selection)
    (princ "\nEncase: select one or more objects to frame.")
    (progn
      (setq entities (tf-selection-list selection)
            targets nil)
      (foreach entity entities
        (if (and (tf-frameable-object-p entity)
                 (not (member entity targets)))
          (setq targets (cons entity targets))))
      (setq targets (reverse targets))
      (if (null targets)
        (princ "\nEncase: no frameable objects selected.")
        (progn
          (setq *tf-preview-text* (tf-entity-content (car targets)))
          (tf-undo-start)
          (setq *tf-busy* t)
          (setq result (tf-apply-targets targets *tf-style* nil))
          (setq *tf-busy* nil)
          (tf-undo-end)
          (tf-report-apply "object frame" result)))))
  (princ)
)

(defun c:TEXTFRAME (/ selection count initial style index entity result applied skipped)
  (tf-load-settings)
  (setq selection (tf-select-texts))
  (if (null selection)
    (princ "\nEncase: no supported text objects selected.")
    (progn
      (setq count (sslength selection))
      (setq initial (tf-style-for-selection selection))
      (setq *tf-preview-text* (tf-first-content selection))
      (if (null (tf-show-dialog initial count))
        (princ "\nEncase: cancelled.")
        (progn
          (tf-save-settings *tf-style*)
          (tf-undo-start)
          (setq *tf-busy* t applied 0 skipped 0 index 0)
          (repeat count
            (setq entity (ssname selection index))
            (tf-manual-clear (tf-group-effective-entity entity))
            (setq result
              (vl-catch-all-apply 'tf-apply-frame (list entity *tf-style*)))
            (if (and result (not (vl-catch-all-error-p result)))
              (progn
                (setq applied (1+ applied))
                (vl-catch-all-apply 'tf-attach-reactor (list entity)))
              (setq skipped (1+ skipped)))
            (setq index (1+ index))
          )
          (setq *tf-busy* nil)
          (tf-undo-end)
          (princ (strcat "\nEncase: " (itoa applied) " frame(s) applied."))
          (if (> skipped 0)
            (princ (strcat "\nEncase: skipped " (itoa skipped)
                           " locked, empty, or unsupported object(s)."))))))
  )
  (princ)
)

(defun c:ENCASE ()
  (c:TEXTFRAME)
)

(defun c:TEXTFRAMEREMOVE (/ selection count index entity result removed skipped)
  (setq selection (tf-select-texts))
  (if (null selection)
    (princ "\nEncase: no supported objects selected.")
    (progn
      (setq count (sslength selection) removed 0 skipped 0 index 0)
      (tf-undo-start)
      (setq *tf-busy* t)
      (repeat count
        (setq entity (ssname selection index))
        (setq result
          (vl-catch-all-apply 'tf-remove-text-frame (list entity)))
        (cond
          ((vl-catch-all-error-p result)
           (setq skipped (1+ skipped)))
          ((eq result 'no-link)
           ;; Nothing to remove, so the reactor can go.
           (vl-catch-all-apply 'tf-detach-reactor (list entity)))
          (result
           (setq removed (1+ removed))
           (vl-catch-all-apply 'tf-detach-reactor (list entity)))
          (t
           ;; Locked layer or failed erase: keep the link and its reactor.
           (setq skipped (1+ skipped))))
        (setq index (1+ index))
      )
      (setq *tf-busy* nil)
      (tf-undo-end)
      (princ (strcat "\nEncase: " (itoa removed) " frame(s) removed."))
      (if (> skipped 0)
        (princ (strcat "\nEncase: skipped " (itoa skipped)
                       " locked or failed object(s).")))))
  (princ)
)

(defun c:TEXTFRAMERELOAD (/ count)
  (tf-load-settings)
  (tf-ensure-editor-reactor)
  (setq *tf-busy* t)
  (setq count (vl-catch-all-apply 'tf-reload-current-space (list t)))
  (if (vl-catch-all-error-p count) (setq count 0))
  (setq *tf-busy* nil)
  (princ (strcat "\nEncase: " (itoa count)
                 " framed text object(s) reloaded in this space."))
  (princ)
)

(defun c:TEXTFRAMERUNLOAD (/ reactor removed)
  (setq removed 0)
  (foreach reactor (tf-reactor-objects :vlr-object-reactor)
    (if (tf-reactor-marker-p (vlr-data reactor))
      (progn
        (vl-catch-all-apply 'vlr-remove (list reactor))
        (setq removed (1+ removed)))))
  (foreach reactor (tf-reactor-objects :vlr-editor-reactor)
    (if (tf-reactor-marker-p (vlr-data reactor))
      (progn
        (vl-catch-all-apply 'vlr-remove (list reactor))
        (setq removed (1+ removed)))))
  (foreach reactor (tf-reactor-objects :vlr-sysvar-reactor)
    (if (tf-reactor-marker-p (vlr-data reactor))
      (progn
        (vl-catch-all-apply 'vlr-remove (list reactor))
        (setq removed (1+ removed)))))
  (setq *tf-pending* nil
        *tf-pending-erase* nil
        *tf-pending-group* nil
        *tf-pending-frame* nil
        *tf-command-active* nil
        *tf-anno-pending* nil
        *tf-auto-armed* nil
        *tf-auto-before* nil
        *tf-auto-space* nil)
  (princ (strcat "\nEncase: " (itoa removed)
                 " LISP reactor(s) removed. Frames remain in the drawing."))
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Extended commands
;;; ---------------------------------------------------------------------------
(defun c:TEXTFRAMEALL (/ keyword targets result)
  (tf-load-settings)
  (initget "Current All")
  (setq keyword
    (getkword "\nFrame all text in [Current space/All layouts] <Current>: "))
  (if (null keyword) (setq keyword "Current"))
  (setq targets
    (if (= keyword "All")
      (tf-all-targets)
      (tf-targets-in-space (tf-active-space))))
  (if (null targets)
    (princ "\nEncase: no supported text objects found.")
    (progn
      (tf-undo-start)
      (setq *tf-busy* t)
      (setq result (tf-apply-targets targets *tf-style* t))
      (setq *tf-busy* nil)
      (tf-undo-end)
      (tf-report-apply "all text" result)))
  (princ)
)

(defun c:TEXTFRAMEFAST (/ selection targets result)
  (tf-load-settings)
  (setq selection (tf-select-texts))
  (setq targets
    (if selection
      (tf-selection-list selection)
      (tf-targets-in-space (tf-active-space))))
  (if (null targets)
    (princ "\nEncase: no supported text objects found.")
    (progn
      (setq *tf-preview-text* (tf-entity-content (car targets)))
      (tf-undo-start)
      (setq *tf-busy* t)
      (setq result (tf-apply-targets targets *tf-style* nil))
      (setq *tf-busy* nil)
      (tf-undo-end)
      (tf-report-apply "fast frame" result)))
  (princ)
)

(defun c:TEXTFRAMEREMOVEALL (/ keyword targets result)
  (tf-load-settings)
  (initget "Current All")
  (setq keyword
    (getkword "\nRemove frames in [Current space/All layouts] <Current>: "))
  (if (null keyword) (setq keyword "Current"))
  (setq targets
    (if (= keyword "All")
      (tf-framed-all-targets)
      (tf-framed-targets-in-current)))
  (if (null targets)
    (princ "\nEncase: no framed text objects found.")
    (progn
      (tf-undo-start)
      (setq *tf-busy* t)
      (setq result (tf-remove-targets targets))
      (setq *tf-busy* nil)
      (tf-undo-end)
      (tf-report-remove "remove all" result)))
  (princ)
)

(defun c:TEXTFRAMERELOADALL (/ count)
  (tf-load-settings)
  (tf-ensure-editor-reactor)
  (tf-ensure-sysvar-reactor)
  (setq *tf-busy* t)
  (setq count (vl-catch-all-apply 'tf-reload-all (list t)))
  (if (vl-catch-all-error-p count) (setq count 0))
  (setq *tf-busy* nil)
  (princ (strcat "\nEncase: " (itoa count)
                 " framed text object(s) reloaded in all layouts."))
  (princ)
)

(defun c:TEXTFRAMECLEAN (/ result)
  (tf-load-settings)
  (tf-undo-start)
  (setq *tf-busy* t)
  (setq result (vl-catch-all-apply 'tf-clean-orphans '()))
  (setq *tf-busy* nil)
  (tf-undo-end)
  (if (vl-catch-all-error-p result)
    (princ (strcat "\nEncase: clean failed: "
                   (vl-catch-all-error-message result)))
    (princ (strcat "\nEncase clean: " (itoa (car result))
                   " orphan frame(s) removed, " (itoa (cadr result))
                   " link(s) repaired.")))
  (princ)
)

(defun c:TEXTFRAMERESTYLE (/ keyword targets style result)
  (tf-load-settings)
  (initget "Framed All")
  (setq keyword
    (getkword "\nRestyle [Framed text/All text] <Framed>: "))
  (if (null keyword) (setq keyword "Framed"))
  (setq targets
    (if (= keyword "All")
      (tf-targets-in-space (tf-active-space))
      (tf-framed-targets-in-current)))
  (if (null targets)
    (princ "\nEncase: no text objects to restyle.")
    (progn
      (setq style (tf-style-for-targets targets))
      (setq *tf-preview-text* (tf-entity-content (car targets)))
      (if (null (tf-show-dialog style (length targets)))
        (princ "\nEncase: cancelled.")
        (progn
          (tf-save-settings *tf-style*)
          (tf-undo-start)
          (setq *tf-busy* t)
          (setq result (tf-apply-targets targets *tf-style* nil))
          (setq *tf-busy* nil)
          (tf-undo-end)
          (tf-report-apply "restyle" result)))))
  (princ)
)

(defun c:TEXTFRAMEMATCH (/ source source-style selection targets result)
  (tf-load-settings)
  (setq source (car (entsel "\nSelect source text or frame: ")))
  (if (null source)
    (princ "\nEncase: no source selected.")
    (progn
      (setq source-style (tf-style-from-entity source))
      (if (null source-style) (setq source-style *tf-style*))
      (setq selection (ssget (list (cons 0 (tf-target-types)))))
      (setq targets
        (vl-remove-if '(lambda (entity) (equal entity source))
                      (tf-selection-list selection)))
      (if (null targets)
        (princ "\nEncase: no destination text selected.")
        (progn
          (setq *tf-preview-text* (tf-entity-content (car targets)))
          (tf-undo-start)
          (setq *tf-busy* t)
          (setq result (tf-apply-targets targets source-style nil))
          (setq *tf-busy* nil)
          (tf-undo-end)
          (tf-report-apply "match" result)))))
  (princ)
)

(defun c:TEXTFRAMEHIDE (/ count)
  (tf-load-settings)
  (setq count (tf-set-frame-visibility t))
  (princ (strcat "\nEncase: hid " (itoa count) " frame entity(s)."))
  (princ)
)

(defun c:TEXTFRAMESHOW (/ count)
  (tf-load-settings)
  (setq count (tf-set-frame-visibility nil))
  (princ (strcat "\nEncase: showed " (itoa count) " frame entity(s)."))
  (princ)
)

(defun c:TEXTFRAMETOGGLE (/ count)
  (tf-load-settings)
  (setq count (tf-set-frame-visibility (not *tf-frames-hidden*)))
  (princ (strcat "\nEncase: frames are now "
                 (if *tf-frames-hidden* "hidden" "visible")
                 " (" (itoa count) " entity(s))."))
  (princ)
)

(defun c:TEXTFRAMEAUTO (/ value)
  (tf-load-settings)
  (initget "On Off Toggle")
  (setq value
    (getkword
      (strcat "\nAuto-frame new text [On/Off/Toggle] <"
              (if *tf-auto-frame* "On" "Off") ">: ")))
  (cond
    ((= value "On") (setq *tf-auto-frame* t))
    ((= value "Off") (setq *tf-auto-frame* nil))
    ((= value "Toggle") (setq *tf-auto-frame* (not *tf-auto-frame*)))
    (t (setq *tf-auto-frame* (not *tf-auto-frame*))))
  (tf-save-settings *tf-style*)
  (princ (strcat "\nEncase: auto-frame new text is "
                 (if *tf-auto-frame* "ON" "OFF") "."))
  (princ)
)

(defun c:TEXTFRAMEANNO (/ value)
  (tf-load-settings)
  (initget "On Off Toggle")
  (setq value
    (getkword
      (strcat "\nRefresh on annotation scale [On/Off/Toggle] <"
              (if *tf-anno-refresh* "On" "Off") ">: ")))
  (cond
    ((= value "On") (setq *tf-anno-refresh* t))
    ((= value "Off") (setq *tf-anno-refresh* nil))
    ((= value "Toggle") (setq *tf-anno-refresh* (not *tf-anno-refresh*)))
    (t (setq *tf-anno-refresh* (not *tf-anno-refresh*))))
  (tf-save-settings *tf-style*)
  (princ (strcat "\nEncase: annotation-scale refresh is "
                 (if *tf-anno-refresh* "ON" "OFF") "."))
  (princ)
)

(defun c:TEXTFRAMEEXTENDED (/ value)
  (tf-load-settings)
  (initget "On Off Toggle")
  (setq value
    (getkword
      (strcat "\nInclude tables, leaders, and blocks [On/Off/Toggle] <"
              (if *tf-extended* "On" "Off") ">: ")))
  (cond
    ((= value "On") (setq *tf-extended* t))
    ((= value "Off") (setq *tf-extended* nil))
    ((= value "Toggle") (setq *tf-extended* (not *tf-extended*)))
    (t (setq *tf-extended* (not *tf-extended*))))
  (tf-save-settings *tf-style*)
  (princ (strcat "\nEncase: extended targets are "
                 (if *tf-extended* "ON" "OFF") "."))
  (princ)
)

(defun tf-print-presets (/ index)
  (if (null *tf-preset-names*)
    (princ "\nEncase: no presets saved.")
    (progn
      (princ "\nEncase presets:")
      (setq index 0)
      (foreach name *tf-preset-names*
        (setq index (1+ index))
        (princ (strcat "\n  " (itoa index) ". " name)))))
  (princ)
)

(defun tf-apply-preset (name targets / style result selection saved-busy)
  (tf-load-presets)
  (setq name (if (tf-text-p name) (tf-trim name) ""))
  (setq style (if (/= name "") (tf-preset-get name) nil))
  (if (null style)
    (progn
      (princ (strcat "\nEncase: preset not found: " name))
      nil)
    (progn
      (setq *tf-style* style)
      (if (null targets)
        (progn
          (setq selection (tf-select-texts))
          (setq targets
            (if selection
              (tf-selection-list selection)
              (tf-targets-in-space (tf-active-space))))))
      (if (null targets)
        (progn
          (princ "\nEncase: no supported text objects found.")
          nil)
        (progn
          (tf-save-settings *tf-style*)
          (tf-undo-start)
          (setq saved-busy *tf-busy* *tf-busy* t)
          (setq result (tf-apply-targets targets *tf-style* nil))
          (setq *tf-busy* saved-busy)
          (tf-undo-end)
          (tf-report-apply (strcat "preset " name) result)
          t))))
)

(defun c:TEXTFRAMEPRESETAPPLY (/ name)
  (tf-load-settings)
  (tf-load-presets)
  (if (null *tf-preset-names*)
    (princ "\nEncase: no presets saved. Save one with TEXTFRAMEPRESET first.")
    (progn
      (tf-print-presets)
      (setq name (getstring T "\nPreset to apply: "))
      (tf-apply-preset name nil)))
  (princ)
)

(defun c:TEXTFRAMEPRESET (/ keyword name style)
  (tf-load-settings)
  (tf-load-presets)
  (initget "Save Load Delete List Apply")
  (setq keyword
    (getkword "\nStyle preset [Save/Load/Delete/List/Apply] <Save>: "))
  (if (null keyword) (setq keyword "Save"))
  (cond
    ((= keyword "Save")
     (setq name (getstring T "\nPreset name: "))
     (if (/= (tf-trim name) "")
       (progn
         (tf-preset-add name *tf-style*)
         (princ (strcat "\nEncase: preset saved: " (tf-trim name))))
       (princ "\nEncase: no name entered.")))
    ((= keyword "Load")
     (if (null *tf-preset-names*)
       (princ "\nEncase: no presets saved.")
       (progn
         (tf-print-presets)
         (setq name (getstring T "\nPreset to load: "))
         (setq style (tf-preset-get name))
         (if style
           (progn
             (setq *tf-style* style)
             (tf-save-settings *tf-style*)
             (princ (strcat "\nEncase: preset loaded: " (tf-trim name))))
           (princ "\nEncase: preset not found.")))))
    ((= keyword "Delete")
     (if (null *tf-preset-names*)
       (princ "\nEncase: no presets saved.")
       (progn
         (tf-print-presets)
         (setq name (getstring T "\nPreset to delete: "))
         (if (tf-preset-delete name)
           (princ (strcat "\nEncase: preset deleted: " (tf-trim name)))
           (princ "\nEncase: preset not found.")))))
    ((= keyword "List")
     (tf-print-presets))
    ((= keyword "Apply")
     (if (null *tf-preset-names*)
       (princ "\nEncase: no presets saved.")
       (progn
         (tf-print-presets)
         (setq name (getstring T "\nPreset to apply: "))
         (tf-apply-preset name nil)))))
  (princ)
)

(defun c:TEXTFRAMEDEFAULT (/ keyword style)
  (tf-load-settings)
  (initget "Save Clear Use")
  (setq keyword
    (getkword "\nDrawing default [Save current/Clear/Use] <Save>: "))
  (if (null keyword) (setq keyword "Save"))
  (cond
    ((= keyword "Save")
     (if (tf-drawing-default-set *tf-style*)
       (princ "\nEncase: current settings saved as the drawing default.")
       (princ "\nEncase: could not save the drawing default.")))
    ((= keyword "Clear")
     (if (tf-drawing-default-clear)
       (princ "\nEncase: drawing default cleared.")
       (princ "\nEncase: could not clear the drawing default.")))
    ((= keyword "Use")
     (setq style (tf-drawing-default-get))
     (if style
       (progn
         (setq *tf-style* style)
         (tf-save-settings *tf-style*)
         (princ "\nEncase: drawing default loaded."))
       (princ "\nEncase: no drawing default is saved."))))
  (princ)
)

(defun c:TEXTFRAMEMANAGER ()
  (tf-load-settings)
  (tf-ensure-editor-reactor)
  (setq *tf-in-manager* t)
  (tf-show-manager)
  (setq *tf-in-manager* nil)
  (princ)
)

(defun c:TEXTFRAMEBATCH (/ keyword targets result)
  (tf-load-settings)
  (initget "Yes No")
  (setq keyword
    (getkword "\nFrame every supported text object in all layouts? [Yes/No] <No>: "))
  (if (not (= keyword "Yes"))
    (princ "\nEncase: batch cancelled.")
    (progn
      (setq targets (tf-all-targets))
      (if (null targets)
        (princ "\nEncase: no supported text objects found.")
        (progn
          (princ (strcat "\nEncase: batch framing " (itoa (length targets))
                         " object(s) in all layouts..."))
          (tf-undo-start)
          (setq *tf-busy* t)
          (setq result (tf-apply-targets targets *tf-style* t))
          (setq *tf-busy* nil)
          (tf-undo-end)
          (tf-report-apply "batch" result)))))
  (princ)
)

(defun c:TEXTFRAMESTATUS (/ style pads mode gap shadow)
  (tf-load-settings)
  (setq style *tf-style*
        mode (tf-opt style "PADMODE")
        pads (tf-style-padding style 1.0)
        gap (tf-style-gap style 1.0)
        shadow (tf-style-shadow style))
  (princ "\nEncase status:")
  (princ (strcat "\n  Drawing units: " (tf-unit-description)))
  (princ (strcat "\n  Shape: " (nth (nth 0 style) *tf-shape-names*)))
  (princ (strcat "\n  Padding L/R/T/B: "
                 (tf-num->str (nth 0 pads)) " / "
                 (tf-num->str (nth 1 pads)) " / "
                 (tf-num->str (nth 2 pads)) " / "
                 (tf-num->str (nth 3 pads))
                 (if (= mode 1)
                   (if (= (tf-opt style "UNIT") (tf-current-unit-code))
                     " (absolute)"
                     (strcat " (absolute, stored in "
                             (tf-unit-name-for (tf-opt style "UNIT")) ")"))
                   " (x text height)")))
  (princ (strcat "\n  Outer gap: " (tf-num->str gap)
                 "  Shadow: "
                 (tf-num->str (car shadow)) ", "
                 (tf-num->str (cadr shadow))))
  (princ (strcat "\n  Background: "
                 (nth (tf-opt style "BG") *tf-bg-names*)
                 (if (= (tf-opt style "BG") 3)
                   (strcat "  Pattern: " (tf-opt style "BGPAT")
                           "  Scale: " (tf-num->str (tf-opt style "BGSCALE"))
                           "  Angle: " (tf-num->str (tf-opt style "BGANGLE")))
                   "")
                 (if (= (tf-opt style "BG") 4)
                   (strcat "  Gradient: " (tf-opt style "GRADNAME"))
                   "")
                 "  Fill color: " (itoa (tf-opt style "BGC"))))
  (princ (strcat "\n  Color: " (itoa (nth 4 style))
                 "  Lineweight: " (tf-num->str (nth 5 style))
                 "  Linetype: " (tf-opt style "LT")
                 "  LT scale: " (tf-num->str (tf-opt style "LTS"))))
  (princ (strcat "\n  Layer: " (nth 7 style)
                 (if (= (nth 6 style) 1) " (text layer)" "")
                 (if (= (tf-opt style "LOCK") 1) " (locked)" "")))
  (princ (strcat "\n  Auto-frame new text: "
                 (if *tf-auto-frame* "ON" "OFF")
                 "  Annotation refresh: "
                 (if *tf-anno-refresh* "ON" "OFF")
                 "  Extended targets: "
                 (if *tf-extended* "ON" "OFF")
                 "  Frames hidden: "
                 (if *tf-frames-hidden* "ON" "OFF")))
  (princ)
)

(defun c:TEXTFRAMEHELP ()
  (tf-show-help)
  (princ)
)

;;; ---------------------------------------------------------------------------
;;; Load-time bootstrap
;;; ---------------------------------------------------------------------------
(defun tf-bootstrap (/ style)
  (vl-catch-all-apply 'vl-load-com '())
  (tf-load-settings)
  (tf-load-presets)
  (setq style (tf-load-drawing-default))
  (if style (tf-save-settings *tf-style*))
  (tf-ensure-editor-reactor)
  (tf-ensure-sysvar-reactor)
  (setq *tf-last-annoscale*
    (vl-catch-all-apply 'getvar (list "CANNOSCALE")))
  (if (vl-catch-all-error-p *tf-last-annoscale*)
    (setq *tf-last-annoscale* nil))
  (setq *tf-manager-all* nil
        *tf-manager-index* 0
        *tf-in-manager* nil)
  (vl-catch-all-apply 'tf-reload-current-space '())
  (vl-catch-all-apply 'tf-update-bootstrap '())
  (princ)
)

(vl-catch-all-apply 'tf-bootstrap '())
(princ (strcat "\nEncase LISP " *tf-build*
               " loaded. Run TEXTFRAMEHELP for commands."))
(princ)
