;;; -*- lexical-binding: t -*-

;;; Emacs source code
(setq find-function-C-source-directory "~/Etc/Programs/emacs-c-code")

;;;; Extensions: ‘no-littering’
(use-package no-littering
  :ensure t)

(defun a-t/get-file-path ()
  "Display the path to the current file, and copy it to the kill-ring."
  (interactive)
  (let* ((file-path (buffer-file-name)))
    (kill-new file-path)
    (message "%s" file-path)))

(keymap-global-set "C-c f" #'a-t/get-file-path)

;;; General Emacs settings
(setopt inhibit-splash-screen t
        initial-scratch-message nil
        visible-bell nil

        ;; Mode line
        mode-line-percent-position nil
        project-mode-line t
        mode-line-position-column-line-format '("%6l:%2C")

        ;; Files
        find-file-visit-truename t
        delete-by-moving-to-trash t

        ;; Clipboard/kill-ring
        save-interprogram-paste-before-kill t
        kill-do-not-save-duplicates t

        ;; ‘view-mode’
        view-read-only t
        view-inhibit-help-message t
        kill-read-only-ok t
        quit-window-kill-buffer t

        ;; Verbosity
        confirm-kill-processes nil
        shell-command-prompt-show-cwd t
        use-short-answers t
        auto-save-no-message t

        ;; ‘query-replace’
        query-replace-show-preview 'both

        ;; Mark
        set-mark-command-repeat-pop t
        exchange-point-and-mark-highlight-region nil

        ;; Mouse
        dnd-indicate-insertion-point t
        mouse-drag-and-drop-region 'control
        mouse-drag-and-drop-region-cut-when-buffers-differ t
        mouse-autoselect-window t
        focus-follows-mouse t

        ;; Resizing
        frame-inhibit-implied-resize t
        frame-resize-pixelwise t
        window-resize-pixelwise t

        ;; Misc.
        bookmark-save-flag 0
        require-final-newline t)

(keymap-global-set "C-c d" #'duplicate-dwim)
(setopt duplicate-line-final-position -1)

(keymap-global-set "C-c p" #'delete-pair)
(setopt delete-pair-blink-delay 0
        delete-pair-push-mark t)

;;;; Enable certain "advanced" functions
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)
(put 'scroll-left 'disabled nil)
(put 'scroll-right 'disabled nil)
(put 'dired-find-alternate-file 'disabled nil)

(use-package apropos
  :custom
  (apropos-sort-by-scores t)
  :config
  (advice-add 'apropos-print :after #'(lambda (&rest _args)
                                        (setq-local truncate-lines nil))))

(use-package help
  :bind
  ( ;; Enable mouse navigation between visited help-mode topics
   (:map help-mode-map
        ("<mouse-9>" . help-go-forward)
        ("<mouse-8>" . help-go-back))
   ;; Bind "C-h C-k" to ‘find-function-on-key’, which is like "C-h k <key> s"
   (:map help-map
         ("C-k" . find-function-on-key)))
  :custom
  (help-window-select t)
  (help-window-keep-selected t)
  (help-enable-completion-autoload nil))

(use-package savehist
  :init
  (savehist-mode 1)
  :config
  (push 'command-history savehist-additional-variables))

(recentf-mode 1)

(setopt auto-save-visited-predicate
        (lambda()
          (not (string-match "\\.gpg" buffer-file-name))))
(auto-save-visited-mode 1)

(context-menu-mode 1)
(xterm-mouse-mode 1) ; for TTY
(setopt xterm-extra-capabilities '(getSelection
                                   setSelection
                                   modifyOtherKeys))

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(line-count-global-mode 1)
(column-number-mode 1)

(global-visual-line-mode 1)
(global-word-wrap-whitespace-mode 1)

;;;; ‘display-line-numbers’
(use-package display-line-numbers ; Builtin
  :hook
  prog-mode text-mode)

;;;; ‘uniquify’
(use-package uniquify ; Builtin
  :custom
  (uniquify-buffer-name-style 'forward))

;;;; ‘electric’
(use-package electric ; Builtin
  :init
  (electric-pair-mode 1)
  (electric-quote-mode 1)
  :custom
  (electric-quote-comment t)
  (electric-quote-string t))

(delete-selection-mode 1)
(setq-default blink-matching-paren-highlight-offscreen t
              show-paren-context-when-offscreen t)

(setq-default fill-column 90
              emacs-lisp-docstring-fill-column nil
              sentence-end-double-space nil)

;; Replace tabs with spaces
(defun a-t/disable-tabs ()
  "Use spaces and not tabs for indentation, unless in ‘makefile-mode’"
  (unless (derived-mode-p 'makefile-mode)
    (indent-tabs-mode -1)))

(add-hook 'prog-mode-hook #'a-t/disable-tabs)

(global-auto-revert-mode 1)
(global-so-long-mode 1)

;; From https://stackoverflow.com/questions/3631220/fix-to-get-smooth-scrolling-in-emacs
(setopt scroll-margin 1
        scroll-step 1
        scroll-conservatively 101
        scroll-preserve-screen-position 1
        mouse-wheel-scroll-amount '(1 ((shift) . 1)
                                      ((meta)) ((control meta) . global-text-scale)
                                      ((control) . text-scale))
        mouse-wheel-progressive-speed nil)

;; From https://karthinks.com/software/even-more-batteries-included-with-emacs/
;; Get DWIM behavior from ‘scroll-other-window’
(setq other-window-scroll-default
      (lambda ()
        (or (get-mru-window nil nil 'not-this-one-dummy)
            (next-window)               ;fall back to next window
            (next-window nil nil 'visible))))

;; Display a counter in I-search, showing total number of matches, as well as the current
;; position in them. Taken from Protesilaos Stavrou.
(setopt isearch-lazy-count t
        lazy-count-prefix-format "(%s/%s) "
        lazy-count-suffix-format nil
        search-whitespace-regexp ".*?")

(package-autosuggest-mode 1)

;;; Security

(setopt trusted-content '("~/Projects/" "~/Documents/")
        auth-sources '("secrets:App Passwords" "~/.authinfo.gpg"))

;; Make local sudo always prompt for a password, as opposed to looking it up in
;; ‘auth-sources’. From
;; https://emacs.stackexchange.com/questions/64062/how-to-avoid-using-auth-sources-when-editing-with-sudo
(setopt tramp-completion-use-auth-sources nil)

(connection-local-set-profile-variables
 'remote-without-auth-sources
 '((auth-sources . nil)))

(connection-local-set-profiles
 '(:application tramp :protocol "sudo"
                :machine "plato" :user "root")
 'remote-without-auth-sources)

(setopt enable-local-variables :safe)

;;; Theme & style

(setq-default cursor-type 'box)

(setopt elisp-fontify-semantically t
        elisp-add-help-echo nil
        font-lock-maximum-decoration 3
        treesit-font-lock-level 3
        compilation-scroll-output t)

;; From https://emacs.stackexchange.com/a/64616
(defun a-t/toggle-alpha-on-fullscreen (&optional frame)
  "Set FRAME's `alpha-background' to 1 if fullscreen and 0.8 otherwise."
  (let ((fullscreen-p (eq (frame-parameter frame 'fullscreen) 'fullboth))
        (current-alpha (frame-parameter frame 'alpha-background)))
    (cond
     ((and
       fullscreen-p
       (< current-alpha 1))
      (set-frame-parameter frame 'alpha-background 1.0))
     ((and
       (not fullscreen-p)
       (or (null current-alpha)
           (= current-alpha 1)))
      (set-frame-parameter frame 'alpha-background 0.8)))))

(add-hook 'window-size-change-functions #'a-t/toggle-alpha-on-fullscreen)

;;;; Style: fringe indicators & window dividers
(setq-default window-divider-default-right-width 3)
(window-divider-mode 1)

(setopt fringe-indicator-alist
        (assq-delete-all 'truncation
                         (assq-delete-all 'continuation
                                          fringe-indicator-alist)))

(defun a-t/modernize-tty ()
  "Replace window borders and special glyphs with more modern looking alternatives."
  (unless (display-graphic-p)
    (let ((display-table (or buffer-display-table
                             standard-display-table)))
      (set-display-table-slot display-table 'vertical-border ?┃) ; Replace pipe with box
                                                                 ; segment
      (set-display-table-slot display-table 'truncation ? )      ; Replace $ with space
      (tty-tip-mode 1))))

(add-hook 'window-configuration-change-hook #'a-t/modernize-tty)

;;;; Style: mode line
(defun a-t/apply-use-icons ()
  "Set icon minor-modes to match `a-t/use-icons'."
  (if a-t/use-icons
      (progn
        (nerd-icons-completion-mode 1)
        (nerd-icons-grep-mode 1)
        (setopt mode-line-collapse-minor-modes-to " ")
        (setopt magit-format-file-function #'magit-format-file-nerd-icons))
    (nerd-icons-completion-mode -1)
    (nerd-icons-grep-mode -1)
    (setopt mode-line-collapse-minor-modes-to " ...")
    (setopt magit-format-file-function #'magit-format-file-default)))

(defun a-t/apply-use-icons-dired ()
  "Set `nerd-icons-dired-mode' in the current dired buffer to match `a-t/use-icons'."
  (nerd-icons-dired-mode (if a-t/use-icons 1 -1)))

(defcustom a-t/use-icons (not (string= (getenv "TERM") "dumb"))
  "Whether to use icons in the mode-line."
  :type 'boolean
  :set (lambda (sym val)
         (set-default sym val)
         (a-t/apply-use-icons)))

(require 'mode-line-config)
(a-t/mode-line-setup 1)

(setopt mode-line-collapse-minor-modes '(not flymake-mode)
        mode-line-collapse-minor-modes-to (if a-t/use-icons " " " ...")
        mode-line-modes-delimiters nil
        mode-line-compact 'long)

;;;; Style: theme
(load "~/.config/emacs/season-colors.el")

(use-package ef-themes
  :ensure t
  :demand t
  :init
  (ef-themes-take-over-modus-themes-mode)

  :bind
  (("<f5>" . a-t/toggle-dark-modus-theme)
   ("C-<f5>" . modus-themes-select))

  :custom
  (modus-themes-mixed-fonts t)
  (modus-themes-bold-constructs t)
  (modus-themes-italic-constructs t)
  (modus-themes-prompts '(ultrabold))

  (ef-dark-palette-overrides
   `((string red-faint)
     (comment fg-dim)
     (bg-hover nil)
     (bg-mode-line-active ,season-dim)
     (cursor ,season-bright)))

  (ef-night-palette-overrides
   `((bg-main "#000000")
     (string red-faint)
     (comment fg-dim)
     (bg-hover nil)
     (cursor ,season-bright)))

  (ef-melissa-dark-palette-overrides
   `((bg-main "#000000")
     (string red-faint)
     (comment fg-dim)
     (bg-hover nil)
     (cursor ,season-bright)))

  (ef-melissa-light-palette-overrides
   `((bg-main "#ffffff")
     (bg-hover nil)
     (cursor ,season-dim)))

  (ef-autumn-palette-overrides
   `((bg-main "#000000")
     (comment fg-dim)
     (bg-hover nil)
     (cursor ,season-bright)
     (info green-warmer)
     (fg-completion-match-0 green-faint)))

  (ef-day-palette-overrides
   `((bg-main "#ffffff")
     (comment fg-dim)
     (bg-hover nil)
     (cursor ,season-bright)))

  :config

  (defun a-t/toggle-dark-modus-theme ()
    (interactive)
    (let ((dark-to-light-p (eq (modus-themes-get-current-theme) season-dark-theme)))

      (if dark-to-light-p
          (progn
            (modus-themes-load-theme season-light-theme)
            (setopt pulsar-tty-color season-bright))
        (progn
          (modus-themes-load-theme season-dark-theme)
          (setopt pulsar-tty-color season-dim)))

      (unless (display-graphic-p)
        (call-process "killall" nil nil nil
                      (if dark-to-light-p
                          "-USR2"
                        "-USR1")
                      "foot"))

      (a-t/set-custom-faces)))

  (modus-themes-load-theme season-dark-theme))

;;;; Style: ‘pulsar’
(use-package pulsar
  :ensure t
  :config
  (setopt pulsar-face 'mode-line-active
          pulsar-region-face 'mode-line-active
          pulsar-region-change-face 'mode-line-active
          pulsar-highlight-face 'mode-line-active
          pulsar-tty-color season-dim
          pulsar-delay 0.03)
  (push 'kill-visual-line pulsar-pulse-functions)
  (push 'minibuffer-complete-and-exit pulsar-pulse-functions)
  (push 'find-function-on-key pulsar-pulse-functions)
  :init
  (pulsar-global-mode))

;;;; Style: ‘shr’
(use-package shr ; Builtin
  :custom
  (shr-use-colors nil)
  (shr-use-fonts nil))

(use-package hl-line ; Builtin
  :demand t
  :hook
  (dired-mode
   elfeed-search-mode
   git-rebase-mode
   grep-mode
   ibuffer-mode
   log-view-mode
   magit-log-mode
   occur-mode
   org-agenda-mode
   pdf-outline-buffer-mode
   proced-mode
   gnus-server-mode
   gnus-browse-mode
   gnus-summary-mode
   gnus-group-mode
   tabulated-list-mode
   apropos-mode))

(defun a-t/disable-visual-line-mode ()
  "Disable ‘visual-line-mode’ and associated modes."
  (unless (derived-mode-p 'hexl-mode)
    (let ((inhibit-message t))
      (visual-line-mode -1)
      (toggle-truncate-lines 1)
      (setq-local cursor-type nil
                  column-number-mode (not hl-line-mode)
                  line-move-visual nil))))

(add-hook 'hl-line-mode-hook #'a-t/disable-visual-line-mode)

(advice-add #'grep-change-to-grep-edit-mode
            :after (lambda()
                     (when hl-line-mode
                       (hl-line-mode -1)
                       (setq-local cursor-type 'box))))

(advice-add #'grep-edit-save-changes
            :after (lambda ()
                     (hl-line-mode 1)))

(advice-add #'occur-edit-mode
            :after (lambda()
                     (when hl-line-mode
                       (hl-line-mode -1)
                       (setq-local cursor-type 'box))))

(advice-add #'occur-cease-edit
            :after (lambda ()
                     (hl-line-mode 1)))

;;;; Style: ‘hl-todo’
(use-package hl-todo
  :ensure t
  :after (flymake nerd-icons)
  :init
  (global-hl-todo-mode)
  :config
  (modify-syntax-entry ?\" "_" hl-todo--syntax-table))

;;; ‘Org’
(load "~/.config/emacs/org-config")

;;; Programming

;; Enable ‘outline-minor-mode’ in elisp. Useful for code folding.
(add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

(use-package autoinsert ; Builtin
  ;; Used to automatically insert header guards & #include macros when a header file has
  ;; the same name as the current (new) C++ file
  :init
  (auto-insert-mode)
  :custom
  (auto-insert-query nil)
  (auto-insert t)
  :config
  (define-auto-insert
    '("\\.\\([Hh]\\|hh\\|hpp\\|hxx\\|h\\+\\+\\)\\'" . "C / C++ header (#pragma once)")
    '(nil "#pragma once" n n _)))

(use-package flymake ; Builtin
  ;; Used for syntax checking. Disable its modeling lighter, but keep the error counters
  :custom
  (flymake-mode-line-lighter "")
  :hook
  (bash-ts-mode . flymake-mode))

(use-package flymake-vale ;; (Under package-vc)
    :after flymake
    :hook
    ((text-mode
      latex-mode
      org-mode
      markdown-mode
      message-mode)
     . (lambda ()
         (flymake-vale-load)
         (flymake-mode))))

;; Trim extraneous white spaces in code files
(use-package ws-butler
  :ensure t
  :init
  (ws-butler-global-mode))

;;;; Extensions: ‘xref’
(use-package xref ; Builtin
  :custom
  (xref-search-program-alist (if (executable-find "rg") 'ripgrep 'grep)))

;;;; Extensions: ‘yasnippet’.
;; Required to get proper auto-completion (e.g. for () after function names) with eglot &
;; clangd
(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode))

;;;; ‘Eglot’
(use-package eglot ; Builtin
  :bind
  (:map eglot-mode-map
        ("M-q" . eglot-format))
  :hook ((c-ts-mode c++-ts-mode python-base-mode) . eglot-ensure)
  :config
  (add-to-list 'eglot-server-programs
               '(c-ts-base-mode . ("clangd"
                                   "--clang-tidy"
                                   "--enable-config"
                                   "--log=verbose"
                                   "--pretty"
                                   "--completion-style=detailed")))

  (add-to-list 'eglot-server-programs
               '(python-ts-base-mode . ("rass" "python")))

  (setq-default eglot-workspace-configuration
                '(:ty (:completions (:completeFunctionParentheses t)
                                    :showSyntaxErrors :json-false)))

  (add-to-list 'eglot-ignored-server-capabilities :inlayHintProvider)
  (add-to-list 'eglot-ignored-server-capabilities :documentHighlightProvider)

  :custom
  (eglot-autoshutdown t)
  (eglot-extend-to-xref t)
  (eglot-sync-connect nil)
  (eglot-code-action-indications '(margin))
  (eglot-semantic-token-types '("macro" "property" "parameter" "enumMember"))
  (eglot-semantic-token-modifiers '("static"))
  (eglot-mode-line-format
   '(("󱉟 "
      eglot-mode-line-menu
      eglot-mode-line-error
      eglot-mode-line-pending-requests
      eglot-mode-line-progress
      eglot-mode-line-action-suggestion))))

;;;; Extensions: ‘eglot-inactive-regions’
(use-package eglot-inactive-regions
  :config
  (eglot-inactive-regions-mode 1))

(with-eval-after-load 'eglot
  (when-let* ((entry (assq 'eglot--managed-mode mode-line-misc-info))
              (fmt (cadr entry)))
    (setcar fmt " ") ; Remove "["
    (setcar (last fmt) " "))) ; Remove "]"

;;;; ‘Treesitter’
(use-package treesit ; Builtin
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'always))

(defun a-t/c-config ():
  "Set custom C/C++ options."
  (setopt c-ts-indent-offset 6)
  (setq-local compile-command "cmake -S .. -B ../build && cmake --build ../build"
              electric-indent-inhibit t)
  (electric-indent-mode -1)
  (keymap-set c-ts-base-mode-map "C-c C-c" #'compile)
  (keymap-set c-ts-base-mode-map "C-c c" #'compile))

(defun a-t/python-config ()
  "Set custom python options."
  (setopt python-indent-guess-indent-offset-verbose nil))

(defun a-t/python-always-send-main (orig-fun start end &optional send-main msg no-cookie)
  (funcall orig-fun start end t msg no-cookie))

(advice-add 'python-shell-send-region :around #'a-t/python-always-send-main)

;;;; Extensions: ‘pyvenv’
(use-package pyvenv
    :ensure t
    :custom
    (pyvenv-mode-line-indicator
     '(pyvenv-virtual-env-name ("[pyvenv:" pyvenv-virtual-env-name "] "))))

(use-package pyvenv-auto
  :ensure t
  :hook
  (python-ts-mode . (lambda()
                      (pyvenv-auto-run)
                      (pyvenv-mode))))

(add-hook 'c-ts-base-mode-hook #'a-t/c-config)
(add-hook 'python-ts-base-mode-hook #'a-t/python-config)

(add-to-list 'auto-mode-alist '("\\.clang\\(-\\(format\\|tidy\\)\\|d\\)" . conf-mode))

(add-hook 'compilation-filter-hook 'ansi-color-compilation-filter)
(add-hook 'shell-mode-hook 'ansi-color-for-comint-mode-on)

;;;; ‘GDB’
(use-package gdb-mi ; Builtin
  :ensure t
  :config

  (defun a-t/gdb--configure-source-buffer ()
    "Configure source buffers during GDB debugging session."
    (when (and (derived-mode-p 'prog-mode)
               (eq gud-minor-mode 'gdbmi))
      (setq-local line-number-mode nil
                  column-number-mode nil
                  mode-line-format-center nil)
      (display-line-numbers-mode 1)
      (line-count-mode -1)
      (visual-line-mode -1)))

  (defun a-t/gdb--configure-special-buffer ()
    "Strip mode-line noise in GDB special buffers."
    (setq-local line-number-mode nil
                column-number-mode nil
                mode-line-format-center nil)
    (line-count-mode -1)
    (visual-line-mode -1))

  (defun a-t/gdb--cleanup-source-buffer ()
    "Restore source buffers after GDB exits."
    (when (and (derived-mode-p 'prog-mode)
               (eq gud-minor-mode 'gdbmi))
      (setq-local mode-line-format-center (default-value 'mode-line-format-center)
                  column-number-mode 1
                  line-number-mode 1)
      (display-line-numbers-mode -1)
      (line-count-mode 1)))

  (add-hook 'gdb-find-file-hook #'a-t/gdb--configure-source-buffer)
  (advice-add #'gdb-init-buffer :after #'a-t/gdb--configure-source-buffer)
  (advice-add #'gdb-reset :before
              (lambda ()
                (dolist (buffer (buffer-list))
                  (with-current-buffer buffer
                    (a-t/gdb--cleanup-source-buffer)))))

  (advice-add #'gdb :before
              (lambda (_command-line)
                (dolist (hook '(gud-mode-hook
                                gdb-script-mode-hook
                                gdb-locals-mode-hook
                                gdb-threads-mode-hook
                                gdb-registers-mode-hook
                                gdb-breakpoints-mode-hook
                                gdb-inferior-io-mode-hook
                                gdb-frames-mode-hook))
                  (add-hook hook #'a-t/gdb--configure-special-buffer))))

  (advice-add #'gdb :after (lambda (_command-line)
                             (gdb-many-windows 1)))

  :custom
  (gdb-debuginfod-enable-setting nil)
  (gdb-show-main t)
  (gud-highlight-current-line t)
  (gdb-stack-buffer-addresses t)
  (gdb-restore-window-configuration-after-quit t))

;;;; Extensions: ‘json-’ and ‘markdown-mode’
(use-package json-mode
  :ensure t
  :config
  (add-to-list 'auto-mode-alist '("\\.jsonc\\'" . json-mode)))

(use-package markdown-mode
  :ensure t)

;;;; Extensions: ‘AUCTeX’
(use-package auctex
  :ensure t
  :hook
  ((LaTeX-mode . TeX-source-correlate-mode)
   (LaTeX-mode . turn-on-reftex)
   (LaTeX-mode . flymake-mode))
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-view-program-selection '((output-pdf "PDF Tools")))
  (TeX-source-correlate-start-server-maybe t)
  (TeX-output-dir "./build")
  (reftex-plug-into-AUCTeX t)
  (reftex-cite-format 'biblatex)
  (bibtex-dialect 'biblatex)
  (TeX-engine 'luatex)
  (TeX-electric-sub-and-superscript t)
  (TeX-electric-macro t))

(add-hook 'TeX-after-compilation-finished-functions
          #'TeX-revert-document-buffer)

;;;; Extensions: ‘pdf-tools’
(use-package pdf-tools
  ;; Used as an emacs-native PDF viewer
  :ensure t
  :init
  (pdf-tools-install)
  :hook
  (pdf-view-mode . (lambda ()
                     (setq pdf-tools-enabled-modes
                           (delq #'pdf-misc-size-indication-minor-mode
                                 pdf-tools-enabled-modes))))
  (pdf-view-mode . pdf-tools-enable-minor-modes)
  :bind
  (:map pdf-view-mode-map
        ([remap image-mouse-increase-size] . pdf-view-enlarge)
        ([remap image-mouse-decrease-size] . pdf-view-shrink))
  :custom
  (pdf-info-epdfinfo-program "/usr/local/bin/epdfinfo")
  (pdf-misc-print-program-executable "lp"))

;;;; Extensions: ‘pdffontetc’
(use-package pdffontetc
  :ensure t)

;;;; Extensions: ‘tuareg’
(use-package tuareg
  :ensure t)

;;; Other QOL packages & libraries

;;;; Extensions: ‘dimmer’
(use-package dimmer
  :init
  (dimmer-mode)
  :config
  (dimmer-configure-which-key)
  (dimmer-configure-org)
  (dimmer-configure-gnus)
  (dimmer-configure-hydra)
  (dimmer-configure-magit)
  (add-to-list 'dimmer-buffer-exclusion-regexps "\\*Completions\\*")
  :custom
  (dimmer-adjustment-mode :foreground)
  (dimmer-fraction 0.35))

;;;; ‘repeat-mode’
(use-package repeat ; Builtin
  :init
  (repeat-mode 1)
  :custom
  (repeat-exit-timeout 1.5))

;;;; Folding
;;;;; Extensions: ‘treesit-fold’
(use-package treesit-fold
  :init
  (global-treesit-fold-mode))

;;;;; Extensions: ‘kirigami’
(use-package kirigami
  :init
  (kirigami-global-mode)
  :custom
  (kirigami-preserve-visual-position t)
  (kirigami-show-menu-bar t)
  (kirigami-show-context-menu t)
  :bind
  (("C-c z o" . kirigami-open-fold)
   ("C-c z r" . kirigami-open-fold-rec)
   ("C-c z O" . kirigami-open-folds)
   ("C-c z c" . kirigami-close-fold)
   ("C-c z C" . kirigami-close-folds)
   ("C-c z t" . kirigami-toggle-fold))
  :config
  (defvar-keymap kirigami-repeat-map
    :doc "Keymap to repeat Kirigami folding commands.  Used in `repeat-mode'."
    :repeat (:hints ((kirigami-open-fold     . "open")
                     (kirigami-open-fold-rec . "open rec")
                     (kirigami-open-folds    . "Open all")
                     (kirigami-close-fold    . "close")
                     (kirigami-close-folds   . "Close all")
                     (kirigami-toggle-fold   . "toggle")))
    "o" #'kirigami-open-fold
    "r" #'kirigami-open-fold-rec
    "O" #'kirigami-open-folds
    "c" #'kirigami-close-fold
    "C" #'kirigami-close-folds
    "t" #'kirigami-toggle-fold))

;;;; ‘Dired’
;; Enable long listing in dired, sort directories before other files, use human-readable
;; file sizes (KB, GB, etc), and don't show hidden files (including . and ..).
(setq-default dired-listing-switches "-Agho --group-directories-first"
              dired-switches-in-mode-line nil)

(use-package dired
  :demand t
  :init
  (require 'dired-x)
  :bind
  (:map dired-mode-map
        ("M-o" . dired-omit-mode))
  :hook
  (dired-mode . dired-omit-mode)
  (dired-mode . turn-on-gnus-dired-mode)
  :custom
  (dired-dwim-target t)
  (dired-omit-verbose nil)
  (dired-mouse-drag-files 'move)
  (dired-auto-revert-buffer t)
  (dired-dwim-target t)
  (image-dired-external-viewer "xdg-open")
  (dired-movement-style 'cycle-files)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-omit-files (rx (or (seq bol (? ".") "#")         ;; emacs autosave files
                            (seq bol "." (not (any "."))) ;; dot-files
                            (seq "~" eol))))              ;; backup-files
  :config
  (advice-add #'wdired-change-to-wdired-mode
              :after (lambda()
                       (when hl-line-mode
                         (hl-line-mode -1)
                         (setq-local cursor-type 'box))))

  (advice-add #'wdired-change-to-dired-mode
              :after (lambda ()
                       (hl-line-mode 1))))

(use-package diredfl
  :ensure t
  :after dired
  :init
  (diredfl-global-mode)
  :custom
  (diredfl-ignore-compressed-flag nil))

;;;; Extensions: ‘jinx’
(defvar-keymap a-t/jinx-prefix-map
  :doc "Prefix map for jinx commands."
  "M-$" #'jinx-correct
  "M-n" #'jinx-next
  "M-a" #'jinx-correct-all)

(use-package jinx
  :ensure t
  :demand t
  :hook (emacs-startup . global-jinx-mode)
  :bind-keymap ("M-$" . a-t/jinx-prefix-map)
  :config
  (setopt jinx-languages "en_US"
          jinx-camel-modes t)
  (define-key jinx-overlay-map (kbd "M-$") nil)
  (define-key jinx-correct-map  (kbd "M-$") nil)

  (dolist (r `( ,(rx ; Don't spellcheck hex colors: #RGB, #RRGGBB, and #RRGGBBAA
                  (seq
                   (group (or
                           (= 3 xdigit)
                           (= 6 xdigit)
                           (= 8 xdigit)))
                   eow))

                ,(rx ; Don't spellcheck file names/extensions
                  (seq
                   bow
                   (zero-or-more alnum)
                   "."
                   (one-or-more alnum)
                   eow))))
    (push r (cdr (assoc t jinx-exclude-regexps))))

  (defun a-t/jinx-skip-path-p (start)
    "Skip if the preceding text forms an absolute path.
    Meant to be used in jinx--predicates to skip file paths."
    (save-excursion
      (goto-char start)
      (thing-at-point-file-at-point)))

  (push #'a-t/jinx-skip-path-p jinx--predicates)

  (defun a-t/jinx-skip-package-p (word-start)
    "Skip if the word at point is an installed package name.
    Handles hyphenated package names in emacs-lisp-mode.
    Meant to be used in jinx--predicates."
    (save-excursion
      (goto-char word-start)
      (let ((start-pos (point)))
        (skip-chars-forward "a-zA-Z0-9-")
        (let* ((potential-name (downcase (buffer-substring-no-properties start-pos (point))))
               (pkg (intern-soft potential-name)))
          (when (and pkg (assq pkg package-alist))
            (point))))))

  (push #'a-t/jinx-skip-package-p jinx--predicates))

;;;; Extensions: ‘abbrevs’
(use-package abbrev ; Builtin, used to automatically correct common misspellings
  :hook
  (text-mode prog-mode)
  :config

  (defun a-t/jinx-save-correction-as-abbrev (overlay word)
    "Save WORD as an expansion for the word under OVERLAY."
    (let* ((beg (overlay-start overlay))
           (end (overlay-end overlay))
           (old-word (downcase (buffer-substring-no-properties beg end))))
      (define-abbrev global-abbrev-table old-word word)
      (write-abbrev-file)))

  (advice-add 'jinx--correct-replace :before #'a-t/jinx-save-correction-as-abbrev))

(use-package wiki-abbrev) ; From package-vc. Used to get abbrevs for common misspellings

;;;; Extensions: ‘multiple-cursors’
(use-package multiple-cursors
  ;; There are MC keybindings in the hydras ‘hydra-mc/*’
  :ensure t
  :demand t)

;;;; Extensions: ‘VEMCO’ Stack

(defun a-t/hide-completions-cursor ()
  "Set ‘cursor-type’ to nil locally.

Meant to be added to ‘completion-list-mode-hook’."
  (setq-local cursor-type nil))

(defun a-t/sort-history-length-alpha (completions)
  "Sort COMPLETIONS with history first, then by length, and finally alphabetically."
  (let ((hist (minibuffer--sort-preprocess-history minibuffer-completion-base)))
    (if (eq minibuffer-history-variable
            (default-value minibuffer-history-variable))
        (minibuffer--sort-by-length-alpha completions)
      (let ((ht (make-hash-table :test #'equal :size (length hist)))
            (index 0))
        (dolist (c hist)
          (unless (gethash c ht)
            (puthash c index ht)
            (incf index)))
        (let ((h nil) (rest nil))
          (dolist (c completions)
            (if-let* ((idx (gethash c ht)))
                (push (cons idx c) h)
              (push c rest)))
          (nconc (mapcar #'cdr (sort h #'car-less-than-car))
                 (minibuffer--sort-by-length-alpha rest)))))))

(use-package minibuffer
  :bind
  (:map minibuffer-local-completion-map
        ([remap minibuffer-complete-word] . self-insert-command)) ; SPC
  :hook
  (minibuffer-setup . cursor-intangible-mode)
  (completion-list-mode . a-t/hide-completions-cursor)

  :config
  (minibuffer-depth-indicate-mode 1)
  (minibuffer-electric-default-mode 1)
  (add-to-list 'display-buffer-alist
               '("\\*Completions\\*"
                 (display-buffer-below-selected)
                 (window-height . 12)))
  :custom
  (read-file-name-completion-ignore-case t)
  (read-buffer-completion-ignore-case t)
  (tab-always-indent 'complete)
  (tab-first-completion 'eol)
  (completion-show-inline-help t)
  (completions-group t)
  (completions-sort 'a-t/sort-history-length-alpha)
  (completion-auto-help 'visible)
  (completion-eager-update t)
  (completion-eager-display 'auto)
  (completions-format 'one-column)
  (minibuffer-visible-completions 'up-down)
  (enable-recursive-minibuffers t)
  (completion-show-help nil)
  (read-minibuffer-restore-windows nil)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (minibuffer-prompt-properties '(read-only t
                                            intangible t
                                            cursor-intangible t face minibuffer-prompt)))

(use-package embark
  :ensure t
  :demand t
  :bind
  (("C-c e" . embark-act)
   ("C-h B" . embark-bindings))
  :init
  (setopt prefix-help-command #'embark-prefix-help-command)
  :config
  (advice-add 'embark-target-completion-list-candidate :filter-return
              (lambda (target)
                (if (and target (minibufferp))
                    (list (car target) (cadr target))
                  target)))

  (push 'embark-insert pulsar-pulse-functions))

(use-package embark-consult
  :ensure t)

(use-package marginalia
  :ensure t
  :custom
  (marginalia-align 'left)
  :init
  (marginalia-mode)
  :config
  ;; Reorder marginalia annotations to place doc strings first.  This is done by modifying
  ;; the marginalia.el annotation functions.
  (load "~/.config/emacs/marginalia-config.el"))

(use-package consult
  :ensure t
  :demand t
  :bind (;; C-c bindings in ‘mode-specific-map’
         ("C-c k" . consult-kmacro)
         ([remap Info-search] . consult-info)
         ;; Other custom bindings
         ("M-y" . consult-yank-pop)
         ("C-x 4 b" . consult-buffer-other-window)
         ;; M-g bindings in ‘goto-map’
         ("M-g f" . consult-flymake)
         ("M-g r" . consult-grep-match)
         ("M-g g" . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g o" . consult-outline)
         ("M-g m" . consult-mark)
         ("M-g k" . consult-global-mark)
         ("M-g i" . consult-imenu)
         ("M-g I" . consult-imenu-multi)
         ;; M-s bindings in ‘search-map’
         ("M-s d" . a-t/consult-fd-home)
         ("M-s D" . consult-fd)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s c" . consult-locate)
         ("M-s L" . consult-line-multi)
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi))
  :init
  (setopt xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref)
  (defun a-t/consult-fd-home ()
    (interactive)
    (consult-fd (getenv "HOME")))

  (setopt consult-fd-args
          '("fd --color=never --hidden --follow --type file")
          consult-ripgrep-args
          '("rg --null --line-buffered --color=never --max-columns=1000 --path-separator /"
            "--smart-case --no-heading --with-filename --line-number --hidden")
          consult-find-args
          '("find -L . -type f")
          consult-grep-args
          '("grep" (consult--grep-exclude-args)
            "--null --line-buffered --color=never --ignore-case"
            "--with-filename --line-number -I -r"))
  :config
  (setopt consult-async-min-input 2)
  (when-let* ((entry (assoc 'perl consult-async-split-styles-alist)))
    (setf (cadr (memq :initial entry)) ?:))

  (defun consult-find-file-with-preview (prompt &optional dir default mustmatch initial pred)
    (interactive)
    (let ((default-directory (or dir default-directory))
          (minibuffer-completing-file-name t))
      (substitute-in-file-name
       (consult--read #'read-file-name-internal
                      :state (consult--file-preview)
                      :prompt prompt
                      :initial (abbreviate-file-name default-directory)
                      :require-match mustmatch
                      :predicate pred
                      :sort t
                      :preview-key '("M-*"
                                     :debounce 0.4 any)))))

  (setopt read-file-name-function #'consult-find-file-with-preview)

  (consult-customize
   consult-theme consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-source-bookmark
   consult-source-file-register consult-source-recent-file
   consult-source-project-recent-file
   consult-ripgrep
   :preview-key "M-*"

   consult-buffer consult-xref :preview-key 'any

   a-t/consult-fd-home consult-fd consult-find consult-locate
   :state (consult--file-preview)
   :sort t
   :preview-key '("M-*" :debounce 0.4 any)))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless partial-completion initials basic))
  ;; (completion-category-defaults nil)
  (completion-category-overrides
   '(
     ;; ‘describe-function’ etc.
     (symbol-help (eager-display . nil))

     (bookmark (eager-display . t))
     (file  (eager-display . t))
     (buffer (eager-display . t))
     (info-menu (eager-display . t))
     (theme (eager-display . t))
     (kill-ring (eager-display . t))

     ;; Consult, embark, etc
     (consult-flymake-error (eager-display . t))
     (consult-grep (eager-display . t))

     ;; ‘consult-buffer’
     (multi-category (eager-display . t))
     ;; ‘consult-line’, ‘consult-mark’ etc
     (consult-location (eager-display . t))
     ;; ‘embark-bindings’
     (embark-keybinding (eager-display . t)))))

;;;; ‘completion-preview’
(use-package completion-preview ; Builtin
  :ensure t
  :demand t
  :bind
  (:map completion-preview-active-mode-map
        ("M-n" . completion-preview-next-candidate)
        ("M-<down>" . completion-preview-next-candidate)
        ("M-p" . completion-preview-prev-candidate)
        ("M-<up>" . completion-preview-prev-candidate)
        ("TAB" . completion-preview-insert)
        ("M-TAB" . completion-preview-complete)
        ("C-M-i" . completion-preview-complete)
        ("M-i" . completion-preview-insert-word))
  :hook
  ((prog-mode text-mode))
  :config
  (push 'org-self-insert-command completion-preview-commands)

  ;; Prevent the *completions* buffer from randomly switching order after first triggering
  ;; it with ‘completion-preview-complete’
  (advice-add #'completion-help-at-point :around
              (lambda (orig &rest args)
                (let ((completion-styles '(basic)))
                  (apply orig args))))
  :custom
  (completion-preview-minimum-symbol-length 2))

;;;; Extensions: ‘nerd-icons’
(use-package nerd-icons
  :ensure t
  :demand t
  :config
  (dolist (entry '(("^Videos$"    nerd-icons-mdicon "nf-md-folder_play")
                   ("^Public$"    nerd-icons-mdicon "nf-md-earth")
                   ("^Templates$" nerd-icons-mdicon "nf-md-folder_file")
                   ("^Games$"     nerd-icons-mdicon "nf-md-gamepad_variant")
                   ("^Etc$"       nerd-icons-mdicon "nf-md-dice_multiple")))
    (add-to-list 'nerd-icons-dir-icon-alist entry)))

(use-package nerd-icons-dired
  :ensure t
  :after (nerd-icons dired)
  :hook
  (dired-mode . a-t/apply-use-icons-dired))

(use-package nerd-icons-completion
  :ensure t
  :init
  (nerd-icons-completion-mode)
  :config
  (setf (cdr (assq 'symbol-help nerd-icons-completion-category-icons))
        '(nerd-icons-codicon "nf-cod-arrow_small_right"  nerd-icons-silver))
  :hook
  (marginalia-mode-hook . nerd-icons-completion-marginalia-setup))

(use-package nerd-icons-grep
  :ensure t
  :after (nerd-icons grep)
  :init
  (nerd-icons-grep-mode))

;;;; Extensions: ‘avy’
(use-package avy
  :ensure t
  :demand t
  :bind
  (("C-;" . avy-goto-char-timer)
   (:map isearch-mode-map ("C-;" . avy-isearch)))

  :config
  (setopt avy-keys '(?q ?s ?d ?f ?g ?h ?j ?k ?l ?m) ; AZERTY
          avy-background t
          avy-all-windows 'all-frames
          avy-timeout-seconds 0.3
          avy-orders-alist '((avy-goto-char-timer . avy-order-closest)
                             (avy-isearch . avy-order-closest))
          avy-single-candidate-jump nil)

  ;; Disable dimmer temporarily while avying
  (advice-add 'avy-goto-char-timer :around
              (lambda (orig &rest args)
                (when (bound-and-true-p dimmer-mode)
                  (dimmer-mode -1))
                (unwind-protect
                    (apply orig args)
                  (dimmer-mode 1)
                  (dimmer-process-all t))))

  (defun avy-action-kill-whole-line (pt)
    (save-excursion
      (goto-char pt)
      (kill-whole-line))
    (select-window
     (cdr
      (ring-ref avy-ring 0)))
    t)

  (defun avy-action-copy-whole-line (pt)
    (save-excursion
      (goto-char pt)
      (cl-destructuring-bind (start . end)
          (bounds-of-thing-at-point 'line)
        (copy-region-as-kill start end)))
    (select-window
     (cdr
      (ring-ref avy-ring 0)))
    t)

  (defun avy-action-yank-whole-line (pt)
    (avy-action-copy-whole-line pt)
    (save-excursion (yank))
    t)

  (defun avy-action-teleport-whole-line (pt)
    (avy-action-kill-whole-line pt)
    (save-excursion (yank)) t)

  (defun avy-action-mark-to-char (pt)
    (activate-mark)
    (goto-char pt))

  (defun avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  (defun avy-action-xref-definitions (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (xref-find-definitions (thing-at-point 'symbol)))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  (defun avy-action-xref-references (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (xref-find-references (thing-at-point 'symbol)))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  (defun avy-show-dispatch-help ()
    "Display available avy actions in a grid, and fontify the keys."
    (let* ((len (length "avy-action-"))
           (fw (frame-width))
           (raw-strings (mapcar
                         (lambda (x)
                           (let* ((key (car x))
                                  (key-str (if (eq key ? ) "SPC" (char-to-string key))))
                             (format "%3s:%-20s"
                                     (propertize key-str 'face 'font-lock-builtin-face)
                                     (substring (symbol-name (cdr x)) len))))
                         avy-dispatch-alist))
           (max-len (1+ (apply #'max (mapcar #'length raw-strings))))
           (strings-len (length raw-strings))
           (per-row (floor fw max-len))
           display-strings)
      (cl-loop for string in raw-strings
               for N from 1 to strings-len do
               (push (concat string " ") display-strings)
               (when (= (mod N per-row) 0) (push "\n" display-strings)))
      (message "%s" (apply #'concat (nreverse display-strings)))))

  (when-let* ((entry (assoc ?n avy-dispatch-alist)))
    (setcar entry ?c))
  (setf (alist-get ?y avy-dispatch-alist) 'avy-action-yank
        (alist-get ?Y avy-dispatch-alist) 'avy-action-yank-whole-line
        (alist-get ?w avy-dispatch-alist) 'avy-action-copy-whole-line
        (alist-get ?W avy-dispatch-alist) 'avy-action-kill-whole-line
        (alist-get ?T avy-dispatch-alist) 'avy-action-teleport-whole-line
        (alist-get ?  avy-dispatch-alist) 'avy-action-mark-to-char
        (alist-get ?! avy-dispatch-alist) 'avy-action-embark
        (alist-get ?. avy-dispatch-alist) 'avy-action-xref-definitions
        (alist-get ?: avy-dispatch-alist) 'avy-action-xref-references))

;;;; Extensions: ‘ace-link’
(use-package ace-link
  :ensure t
  :after avy
  :init
  (ace-link-setup-default)
  :config
  (with-eval-after-load 'gnus
    (define-key gnus-summary-mode-map (kbd "M-o") #'ace-link-gnus)
    (define-key gnus-article-mode-map (kbd "M-o") #'ace-link-gnus))
  (with-eval-after-load 'org
    (define-key org-mode-map (kbd "M-o") #'ace-link-org))
  (with-eval-after-load 'ert
    (define-key ert-results-mode-map "o" 'ace-link-help))
  (keymap-global-set "M-o" #'ace-link-addr))

;;;; Extensions: ‘hydra’
(use-package hydra
  :ensure t
  :config

  ;; From https://github.com/itsjeyd/.emacs.d/blob/emacs24/init.el
  (defhydra hydra-mc ()
    "MC"
    ("m" er/expand-region "expand")
    ("n" mc/mark-next-like-this "next")
    ("p" mc/mark-previous-like-this "prev")
    ("s" hydra-mc-symbols/body "symbols" :color blue)
    ("w" hydra-mc-words/body "symbols" :color blue)

    ("S" hydra-mc-skip/body "skip" :color blue)
    ("U" hydra-mc-unmark/body "unmark" :color blue)
    ("o" hydra-mc-operate/body "operate" :color blue)
    ("C-'" mc-hide-unmatched-lines-mode "hide unmatched"))

  (defhydra hydra-mc-symbols ()
    "MC (symbols)"
    ("n" mc/mark-next-symbol-like-this "next")
    ("p" mc/mark-previous-symbol-like-this "prev")
    ("a" hydra-mc-symbols-all/body "all symbols" :color blue)
    ("S" hydra-mc-skip/body "skip" :color blue)
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-symbols-all ()
    "MC (all symbols)"
    ("l" mc/mark-all-symbols-like-this "like this")
    ("f" mc/mark-all-symbols-like-this-in-defun "in defun")
    ("b" hydra-mc-symbols/body "exit" :color blue)
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-words ()
    "MC (words)"
    ("n" mc/mark-next-word-like-this "next")
    ("p" mc/mark-previous-word-like-this "prev")
    ("a" hydra-mc-words-all/body "all words" :color blue)
    ("S" hydra-mc-skip/body "skip" :color blue)
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-symbols-all ()
    "MC (all words)"
    ("l" mc/mark-all-words-like-this "like this")
    ("f" mc/mark-all-words-like-this-in-defun "in defun")
    ("b" hydra-mc-words/body "exit" :color blue)
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-skip ()
    "MC (skip)"
    ("n" mc/skip-to-next-like-this "next")
    ("p" mc/skip-to-previous-like-this "prev")
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-unmark ()
    "MC (unmark)"
    ("n" mc/unmark-next-like-this "next")
    ("p" mc/unmark-previous-like-this "prev")
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-operate ()
    "MC (operate)"
    ("n" mc/insert-numbers "number")
    ("l" mc/insert-letters "letters")
    ("s" mc/sort-regions "sort")
    ("r" mc/reverse-regions "reverse")
    ("q" hydra-mc/body "exit" :color blue))

  (defhydra hydra-mc-edit (:color blue)
    "MC (edit)"
    ("l" mc/edit-lines "lines")
    ("b" mc/edit-beginnings-of-lines "beginnings")
    ("e" mc/edit-ends-of-lines "ends"))

  (defun a-t/er-expand-and-mc-hydra (arg)
    "Expand region if it’s not active, then activate the ER/MC hydra."
    (interactive "p")
    (unless (region-active-p)
      (er/expand-region arg))
    (hydra-mc/body))

  (defun a-t/er-mark-symbol-and-mc-hydra ()
    "Mark symbol, then activate the ER symbol/MC hydra."
    (interactive)
    (unless (region-active-p)
      (er/mark-symbol))
    (hydra-mc-symbols/body))

  (defun a-t/er-mark-word-and-mc-hydra ()
    "Mark word, then activate the ER word/MC hydra."
    (interactive)
    (unless (region-active-p)
      (er/mark-word))
    (hydra-mc-words/body))

  ;; Key Bindings
  (keymap-global-set "C-c m" #'a-t/er-expand-and-mc-hydra)
  (keymap-global-set "C-c s" #'a-t/er-mark-symbol-and-mc-hydra)
  (keymap-global-set "C-c w" #'a-t/er-mark-word-and-mc-hydra)
  (keymap-global-set "C-c l" #'hydra-mc-edit/body)

  (defhydra hydra-buffers-and-windows (global-map "C-x")
    "Manage windows and buffers."
    ("<left>" windmove-left "Move to left window" :column "Movement")
    ("<right>" windmove-right "Move to right window" :column "Movement")
    ("<up>" windmove-up "Move to window above" :column "Movement")
    ("<down>" windmove-down "Move to window below" :column "Movement")

    ("X" split-frame "Split frame" :column "Frames" :color blue)
    ("M" merge-frames "Merge frames" :column "Frames")

    ("w" hydra-flip-windows/body "Flip windows" :column "Windows" :color blue)
    ("k" kill-current-buffer "Kill current buffer" :column "Buffer")
    ("C-f" find-file "Find file" :color blue :column "Buffer")
    ("C-s" save-buffer "Save" :color blue :column "Buffer")
    ("b" consult-buffer "Switch to buffer" :color blue :column "Buffer")
    ("d" dired "Dired" :color blue :column "Buffer")
    ("C-d" dired "Dired" :color blue :column "Buffer")
    ("0" delete-window "Delete current window" :color blue :column "Windows")
    ("1" delete-other-windows "Delete other windows" :color blue :column "Windows")
    ("2" split-window-below "Split window below" :column "Windows")
    ("3" split-window-right "Split window to the right" :column "Windows")
    ("q" nil "Quit" :column "Quit")
    ("RET" nil "Quit" :column "Quit"))

  (defhydra hydra-flip-windows()
    "Flip windows horizontally/vertically."
    ("<left>" window-layout-flip-leftright "Flip windows horizontally" :column "Horizontal")
    ("<right>" window-layout-flip-leftright "Flip windows horizontally" :column "Horizontal")
    ("<up>" window-layout-flip-topdown "Flip windows vertically" :column "Vertical")
    ("<down>" window-layout-flip-topdown "Flip windows vertically" :column "Vertical")
    ("t" window-layout-transpose "Transpose windows" :column "Other")
    ("c" window-layout-rotate-clockwise "Rotate windows clockwise" :column "Other")
    ("a" window-layout-rotate-anticlockwise "Rotate windows anticlockwise" :column "Other")
    ("b" hydra-buffers-and-windows/body "Back" :column "Back" :color blue)
    ("q" nil "Quit" :column "Quit")
    ("RET" nil "Quit" :column "Quit"))

  ;; Prevent window-layout-flip-* from using repeat-mode, which overrides the hydra
  (setopt window-layout-flip-repeat-map nil))

;;;; Extensions: ‘vundo’
(use-package vundo
  :ensure t
  :config
  (setopt vundo-glyph-alist vundo-unicode-symbols
          vundo-popup-time 4.0))

;;;; Extensions: ‘magit’
(use-package magit
  :ensure t
  :init
  :custom
  (vc-follow-symlinks t)
  (magit-format-file-function (if a-t/use-icons
                                  #'magit-format-file-nerd-icons
                                #'magit-format-file-default))
  (magit-diff-use-indicator-faces t))

(use-package forge
  :ensure t
  :after magit)

;;;; Extensions: ‘expand-region’
(use-package expand-region
  :ensure t
  :custom
  (expand-region-smart-cursor t))

;;; ‘Gnus’
(load "~/.config/emacs/gnus-config.el")

;;;; Extensions: ‘elfeed’
(load "~/.config/emacs/elfeed-config")

;;;; Extensions: ‘page-break-line’
(use-package page-break-lines
  :ensure t
  :init
  (global-page-break-lines-mode)
  :config
  (add-to-list 'page-break-lines-modes 'c-mode)
  (add-to-list 'page-break-lines-modes 'c++-mode)
  (add-to-list 'page-break-lines-modes 'emacs-news-mode))

;;;; Extensions: ‘highlight-doxygen’
(use-package highlight-doxygen
  :ensure t
  :custom-face
  (highlight-doxygen-comment ((t (:background unspecified))))
  :config
  (highlight-doxygen-global-mode))

;;;; Extensions: ‘xr’
(use-package xr
  :ensure t)

;;;; Extensions: ‘goto-address’
(use-package goto-addr ; Builtin
  :hook
  ((text-mode . goto-address-mode)
   (prog-mode . goto-address-prog-mode)))

;;;; Extensions: ‘auto-capitalize’ (from user-lisp)
(use-package auto-capitalize
  :init
  (auto-capitalize-global-mode)
  :hook
  ((TeX-mode . auto-capitalize-tex-mode)
   (org-mode . auto-capitalize-org-mode)
   (sgml-mode . auto-capitalize-sgml-mode)
   (nxml-mode . auto-capitalize-xml-mode))
  :config
  (auto-capitalize-add-fixed-case-words '("FIXME" "TODO" "TeX" "LaTeX")))

;;;; Extensions: ‘auto-read-only’ (Under package-vc)
(use-package auto-read-only
  :init
  (auto-read-only-mode 1)
  :custom
  (auto-read-only-protect-projects t)
  :config
  (add-to-list 'auto-read-only-file-regexps
               (rx (literal (expand-file-name find-function-C-source-directory)))))

;;;; Extensions: ‘beginend’
(use-package beginend
  :ensure t
  :init
  (beginend-global-mode))

;;;; Extensions: ‘lorem-ipsum’
(use-package lorem-ipsum
  :ensure t)

;;;; Extensions: ‘move-text’
(use-package move-text
  :ensure t
  :config
  (move-text-default-bindings))

;;;; Extensions: ‘whole-line-or-region’
(use-package whole-line-or-region
  :ensure t
  :init
  (whole-line-or-region-global-mode)
  :config
  (push 'whole-line-or-region-kill-region pulsar-pulse-functions)
  (push 'whole-line-or-region-kill-region pulsar-pulse-region-functions)
  (push 'whole-line-or-region-kill-ring-save pulsar-pulse-region-functions)

  ;; Based on
  ;; https://github.com/purcell/whole-line-or-region/issues/16#issuecomment-870494559
  (defun a-t/comment-whole-line-or-region (prefix)
    "Wrapper around ‘whole-line-or-region-comment-dwim-2’.

The original function does nothing on empty lines. This fixes that by
calling ‘comment-dwim’ in that case."
    (interactive "*P")
    (if (a-t/current-line-empty-p)
        (call-interactively 'comment-dwim)
      (call-interactively 'whole-line-or-region-comment-dwim-2)))

  (defun a-t/current-line-empty-p ()
    "Check whether the current line is empty."
    (save-excursion
      (beginning-of-line)
      (looking-at-p "[[:blank:]]*$")))

  :bind
  ("M-;" . a-t/comment-whole-line-or-region))

;;;; Extensions: ‘hungry-delete’
(use-package hungry-delete
  :ensure t
  :init
  (global-hungry-delete-mode)
  :custom
  (hungry-delete-join-reluctantly t)
  :config
  (dolist (hungry-command '(hungry-delete-backward
                            hungry-delete-forward))
    (push hungry-command completion-preview-commands)))

;;;; Extensions: ‘wiki-summary’
(use-package wiki-summary
  :ensure t)

;;;; Extensions: ‘csv-mode’
(use-package csv-mode
  :ensure t
  :hook
  (csv-mode . csv-guess-set-separator)
  :custom
  (csv-align-max-width 12)
  (csv-align-padding 2)
  (csv-align-style 'centre))

;;; Misc: ‘fortune’
(use-package fortune
  :custom
  (fortune-dir "~/Etc/fortunes/")
  :config
  (advice-add 'fortune :after (lambda (&optional _file)
                                (view-mode))))

;;;; Misc: ‘grep’
(use-package grep
  :custom
  (grep-use-headings t))

;;;; Misc: ‘man’
(use-package man
  :custom
  (Man-notify-method 'aggressive)
  (Man-width-max 90))

;;;; Misc: ‘hippie-expand’
(use-package hippie-exp
  :demand t
  :bind
  ([remap dabbrev-expand] . hippie-expand)
  :config
  (add-to-list 'hippie-expand-try-functions-list #'yas-hippie-try-expand))

;;; Custom faces
(load "~/.config/emacs/faces-config.el")

;;;; Misc: ‘custom’
;; Moved out of init file to keep things tidy.
(use-package custom ; Builtin
  :custom
  (custom-file "~/.config/emacs/custom.el")
  :config
  (load custom-file))

;; Local Variables:
;; jinx-local-words: "init lp"
;; End:
