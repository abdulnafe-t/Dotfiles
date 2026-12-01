;;; -*- lexical-binding: t -*-

;;; Extensions: ‘no-littering’
(use-package no-littering
  :ensure t
  :demand t)

;;; General Emacs settings
(use-package emacs
  :ensure nil
  :init

  (menu-bar-mode -1)
  (tool-bar-mode -1)
  (scroll-bar-mode -1)

  (column-number-mode 1)

  (global-word-wrap-whitespace-mode 1)

  (context-menu-mode 1)

  (recentf-mode 1)

  (delete-selection-mode 1)

  (global-auto-revert-mode 1)
  (global-so-long-mode 1)

  (package-autosuggest-mode 1)

  (window-divider-mode 1)

  :bind
  (("C-c d" . (lambda ()
                (interactive)
                (duplicate-dwim)
                (deactivate-mark)))
   ("C-c p" . delete-pair))

  :custom

  ;; Noise
  (inhibit-splash-screen t)
  (initial-scratch-message nil)
  (visible-bell nil)

  ;; Server
  (server-log t)
  (server-client-instructions nil)

  ;; Mode line
  (mode-line-percent-position nil)
  (project-mode-line t)
  (mode-line-position-column-line-format '("%6l:%2C"))

  ;; Files
  (find-file-visit-truename t)
  (delete-by-moving-to-trash t)
  (bookmark-save-flag 0)

  ;; Backup
  (backup-directory-alist '(("." . "~/.config/emacs/all_backups/")))
  (backup-by-copying t)

  ;; Clipboard/kill-ring
  (save-interprogram-paste-before-kill t)
  (kill-do-not-save-duplicates t)

  ;; General editing settings
  (fill-column 80)
  (emacs-lisp-docstring-fill-column nil)
  (sentence-end-double-space nil)
  (require-final-newline t)
  (duplicate-line-final-position -1)
  (delete-pair-blink-delay 0)
  (delete-pair-push-mark t)

  ;; ‘view-mode’
  (view-read-only t)
  (view-inhibit-help-message t)
  (kill-read-only-ok t)
  (quit-window-kill-buffer t)

  ;; Verbosity
  (confirm-kill-processes nil)
  (shell-command-prompt-show-cwd t)
  (use-short-answers t)
  (auto-save-no-message t)

  ;; ‘query-replace’
  ;; (query-replace-show-preview 'both)

  ;; Packages
  (package-menu-use-current-if-no-marks nil)

  ;; Projects
  (project-vc-merge-submodules nil)

  ;; Mark & region
  (set-mark-command-repeat-pop t)
  (exchange-point-and-mark-highlight-region nil)
  (highlight-nonselected-windows t)

  ;; Mouse
  (dnd-indicate-insertion-point t)
  (mouse-drag-and-drop-region 'control)
  (mouse-drag-and-drop-region-cut-when-buffers-differ t)
  (mouse-drag-and-drop-region-cross-program t)
  (mouse-autoselect-window t)
  (focus-follows-mouse t)

  ;; Resizing
  (frame-inhibit-implied-resize t)
  (frame-resize-pixelwise t)
  (window-resize-pixelwise t)

  ;; Scrolling
  (scroll-margin 1)
  (scroll-conservatively 10)
  (scroll-preserve-screen-position 1)
  (mouse-wheel-progressive-speed nil)
  (auto-window-vscroll nil)
  (comint-scroll-to-bottom-on-input 'this)

  ;; Display a counter in I-search, showing total number of matches, as well as
  ;; the current position in them. Taken from Protesilaos Stavrou.
  (isearch-lazy-count t)
  (lazy-count-prefix-format "(%s/%s) ")
  (lazy-count-suffix-format nil)
  (search-whitespace-regexp ".*?")

  ;; Security
  (trusted-content '("~/Projects/" "~/Documents/"))
  (auth-sources '("secrets:App Passwords" "~/.authinfo.gpg"))
  ;; Make local sudo always prompt for a password, as opposed to looking it up in
  ;; ‘auth-sources’. From
  ;; https://emacs.stackexchange.com/questions/64062/how-to-avoid-using-auth-sources-when-editing-with-sudo

  (tramp-completion-use-auth-sources nil)
  (enable-local-variables :safe)

  ;; Fontification
  (elisp-fontify-semantically t)
  (elisp-add-help-echo nil)
  (font-lock-maximum-decoration 3)
  (treesit-font-lock-level 3)
  (redisplay-skip-fontification-on-input t)

  ;; Misc.
  (auto-save-visited-predicate
   #'(lambda()
       (not (string-match "\\.gpg" buffer-file-name))))
  (uniquify-buffer-name-style 'forward)
  (blink-matching-paren-highlight-offscreen t)
  (show-paren-context-when-offscreen t)
  (compilation-scroll-output 'first-error)
  (window-divider-default-right-width 3)
  (fringe-indicator-alist
   (assq-delete-all 'truncation
                    (assq-delete-all 'continuation
                                     fringe-indicator-alist)))

  :config

  (add-hook 'prog-mode-hook #'visual-line-mode)
  (add-hook 'text-mode-hook #'visual-line-mode)

  (defun a-t/get-file-path ()
    "Display the path to the current file, and copy it to the kill-ring."
    (interactive)
    (let* ((file-path (if (derived-mode-p 'dired-mode)
                          (dired-current-directory)
                        (buffer-file-name))))
      (if (null file-path)
          (message "Buffer not visiting a file.")
        (kill-new file-path)
        (message "%s" file-path))))

  (keymap-global-set "C-c f" #'a-t/get-file-path)

  ;; Replace tabs with spaces
  (defun a-t/disable-tabs ()
    "Use spaces and not tabs for indentation, unless in ‘makefile-mode’"
    (unless (derived-mode-p 'makefile-mode)
      (indent-tabs-mode -1)))

  (add-hook 'prog-mode-hook #'a-t/disable-tabs)

  (defun a-t/fill-to-end (char)
    "Fill the end of the current line up to ‘fill-column’ with CHAR."
    (interactive "cFill Character:")
    (save-excursion
      (end-of-line)
      (unless (zerop (skip-syntax-backward "[ \t]"))
        (let ((show-trailing-whitespace t))
          (kill-line)))
      (unless (or
               (bolp)
               (memq (char-before) `(,char ,comment-start)))
        (insert-char ?\s))
      (while (< (current-column) fill-column)
        (insert-char char))))

  (keymap-global-set "C-c ;" #'a-t/fill-to-end)

  ;; Enable certain "advanced" functions
  (put 'downcase-region 'disabled nil)
  (put 'upcase-region 'disabled nil)
  (put 'scroll-left 'disabled nil)
  (put 'scroll-right 'disabled nil)
  (put 'dired-find-alternate-file 'disabled nil)
  (put 'narrow-to-region 'disabled nil)

  (auto-save-visited-mode 1)

  (connection-local-set-profile-variables
   'remote-without-auth-sources
   '((auth-sources . nil)))

  (connection-local-set-profiles
   '(:application tramp :protocol "sudo"
                  :machine "plato" :user "root")
   'remote-without-auth-sources)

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

  (defun a-t/modernize-tty ()
    "Replace special glyphs with more modern looking alternatives."
    (unless (display-graphic-p)
      (let ((display-table (or buffer-display-table
                               standard-display-table)))
        (set-display-table-slot display-table 'vertical-border ?┃)
        (set-display-table-slot display-table 'truncation ? )
        (tty-tip-mode 1))))

  (add-hook 'window-configuration-change-hook #'a-t/modernize-tty)

  ;; Enable ‘outline-minor-mode’ in elisp. Useful for code folding.
  (add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)

  (add-hook 'occur-hook (lambda () (switch-to-buffer-other-window "*Occur*")))

  ;; Programming
  (add-to-list 'auto-mode-alist
               '("\\.clang\\(-\\(format\\|tidy\\)\\|d\\)" . conf-mode))

  (add-hook 'compilation-filter-hook (lambda ()
                                       (unless (derived-mode-p 'grep-mode)
                                         (ansi-color-compilation-filter))))
  (add-hook 'shell-mode-hook 'ansi-color-for-comint-mode-on))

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

(use-package term/xterm
  :init
  (xterm-mouse-mode 1) ; For TTY
  :custom
  (xterm-extra-capabilities '(getSelection
                              setSelection
                              modifyOtherKeys)))

;;;; Extensions: ‘line-count’
(use-package line-count ; From user-lisp
  :init
  (line-count-global-mode 1))

;;;; ‘display-line-numbers’
(use-package display-line-numbers ; Builtin
  :hook
  prog-mode text-mode
  :config
  (setq-default display-line-numbers-grow-only t
                display-line-numbers-width 4))

;;;; ‘electric’
(use-package electric ; Builtin
  :init
  (electric-pair-mode 1)
  (electric-quote-mode 1)
  (electric-indent-mode 1)
  :custom
  (electric-quote-comment t)
  (electric-quote-string t))

;;; Theme & style
;;;; Style: mode line
(defun a-t/apply-use-icons ()
  "Set icon minor-modes to match `a-t/use-icons'."
  (if a-t/use-icons
      (progn
        (nerd-icons-completion-mode 1)
        (nerd-icons-grep-mode 1)
        (nerd-icons-ibuffer-mode 1)
        (setopt mode-line-collapse-minor-modes-to " "
                magit-format-file-function #'magit-format-file-nerd-icons))
    (nerd-icons-completion-mode -1)
    (nerd-icons-grep-mode -1)
    (nerd-icons-ibuffer-mode -1)
    (setopt mode-line-collapse-minor-modes-to " ..."
            magit-format-file-function #'magit-format-file-default)))

(defcustom a-t/use-icons (not (string= (getenv "TERM") "dumb"))
  "Whether to use icons in the mode-line."
  :type 'boolean
  :set (lambda (sym val)
         (set-default sym val)
         (a-t/apply-use-icons)))

(use-package mode-line-config
  :demand t
  :init
  (a-t/mode-line-setup 1)
  :custom
  (mode-line-collapse-minor-modes '(not flymake-mode))
  (mode-line-modes-delimiters nil)
  (mode-line-compact 'long))

;;;; Style: theme
(load "~/.config/emacs/season-colors.el")

(use-package ef-themes
  :ensure t
  :demand t
  :init
  (ef-themes-take-over-modus-themes-mode)

  :bind
  (("<f5>" . ef-themes-toggle)
   ("C-<f5>" . ef-themes-select))

  :custom
  (modus-themes-mixed-fonts t)
  (modus-themes-bold-constructs t)
  (modus-themes-italic-constructs t)
  (modus-themes-prompts '(ultrabold))
  (modus-themes-to-toggle `(,season-dark-theme ,season-light-theme))

  (modus-themes-common-palette-overrides
   `((comment fg-dim)
     (cursor ,season-bright)
     (bg-hover nil)
     (string red-faint)))

  (ef-night-palette-overrides
   `((bg-main "#000000")
     (bg-mode-line-active ,season-dim)
     (preprocessor blue-cooler)))

  (ef-melissa-dark-palette-overrides
   `((bg-main "#000000")
     (bg-mode-line-active ,season-dim)))

  (ef-melissa-light-palette-overrides
   `((bg-main "#ffffff")
     (cursor ,season-dim)))

  (ef-autumn-palette-overrides
   `((bg-main "#000000")
     (warning yellow-warmer)
     (underline-warning warning)
     (underline-note fg-prominent-note)
     (fnname-call olive)
     (fnname green-cooler)))

  (ef-day-palette-overrides
   `((bg-main "#ffffff")
     (cursor ,season-dim)))

  :config
  (modus-themes-load-theme season-dark-theme))

;;;; Style: ‘pulsar’
(use-package pulsar
  :ensure t
  :init
  (pulsar-global-mode)
  :custom
  (pulsar-face 'mode-line-active)
  (pulsar-region-face 'mode-line-active)
  (pulsar-region-change-face 'mode-line-active)
  (pulsar-highlight-face 'mode-line-active)
  (pulsar-delay 0.06)
  (pulsar-iterations 2)
  :config
  (push 'kill-visual-line pulsar-pulse-functions)
  (push 'minibuffer-complete-and-exit pulsar-pulse-functions)
  (push 'find-function-on-key pulsar-pulse-functions))

;;;; Style: ‘shr’
(use-package shr ; Builtin
  :custom
  (shr-use-colors nil)
  (shr-use-fonts nil))

(defun a-t/toggle-truncate-lines ()
  "Toggle line truncation."
  (unless (derived-mode-p 'hexl-mode)
    (let ((inhibit-message t))
      (toggle-truncate-lines hl-line-mode)
      (setq-local cursor-type (if hl-line-mode nil 'box)
                  column-number-mode (not hl-line-mode)
                  line-move-visual (not hl-line-mode)))))

(use-package hl-line ; Builtin
  :demand t
  :hook
  ((dired-mode
    elfeed-search-mode
    git-rebase-mode
    grep-mode
    ibuffer-mode
    log-view-mode
    magit-log-mode
    occur-mode
    xref--xref-buffer-mode
    org-agenda-mode
    pdf-outline-buffer-mode
    proced-mode
    gnus-server-mode
    gnus-browse-mode
    gnus-summary-mode
    gnus-group-mode
    tabulated-list-mode
    apropos-mode)

   (hl-line-mode . a-t/toggle-truncate-lines))

  :config
  (advice-add #'grep-change-to-grep-edit-mode
              :after (lambda()
                       (when hl-line-mode
                         (hl-line-mode -1))))

  (advice-add #'grep-edit-save-changes
              :after (lambda ()
                       (hl-line-mode 1)))

  (advice-add #'occur-edit-mode
              :after (lambda()
                       (when hl-line-mode
                         (hl-line-mode -1))))

  (advice-add #'occur-cease-edit
              :after (lambda ()
                       (hl-line-mode 1)))

  (advice-add #'xref-change-to-xref-edit-mode
              :after (lambda()
                       (when hl-line-mode
                         (hl-line-mode -1))))

  (advice-add #'xref-edit-save-changes
              :after (lambda ()
                       (hl-line-mode 1))))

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

(use-package autoinsert ; Builtin
  :init
  (auto-insert-mode)
  :custom
  (auto-insert-query t)
  (auto-insert t)
  :config
  (define-auto-insert
    '("\\.\\([Hh]\\|hh\\|hpp\\|hxx\\|h\\+\\+\\)\\'" . "C / C++ header (#pragma once)")
    '(nil "#pragma once" n n -))

  (define-auto-insert
    '("\\.\\([Cc]\\|cc\\|cpp\\|cxx\\|c\\+\\+\\)\\'" . "C / C++ program (with line breaks)")
    '(nil "#include \""
          (let ((stem (file-name-sans-extension buffer-file-name))
                ret)
            (dolist (ext '("H" "h" "hh" "hpp" "hxx" "h++") ret)
              (when (file-exists-p (concat stem "." ext))
                (setq ret (file-name-nondirectory (concat stem "." ext))))))
          & "\"\n\n" | -10)))

(use-package flymake ; Builtin
  :custom
  (flymake-mode-line-lighter "")
  :hook
  (bash-ts-mode . flymake-mode)
  :config
  (keymap-global-set "M-g f" #'flymake-show-buffer-diagnostics)
  (keymap-global-set "M-g F" #'flymake-show-project-diagnostics)

  (keymap-set flymake-project-diagnostics-mode-map "q" #'quit-window))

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

(use-package flymake-cpppcheck ; From user-lisp
  :after flymake
  :hook (eglot-managed-mode . flymake-cppcheck-setup))

;; Trim extraneous white spaces in code files
(use-package ws-butler
  :ensure t
  :init
  (ws-butler-global-mode))

;;;; Extensions: ‘xref’
(use-package xref ; Builtin
  :custom
  (xref-search-program (if (executable-find "rg") 'ripgrep 'grep)))

;;;; Extensions: ‘yasnippet’.
;; Required to get proper auto-completion (e.g. for () after function names)
;; with eglot & clangd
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

  (when-let* ((entry (assq 'eglot--managed-mode mode-line-misc-info))
              (fmt (cadr entry)))
    (setcar fmt " ") ; Remove "["
    (setcar (last fmt) " ")) ; Remove "]"

  :custom
  (eglot-autoshutdown t)
  (eglot-extend-to-xref t)
  (eglot-sync-connect nil)
  (eglot-code-action-indications '(margin))
  (eglot-semantic-token-types
   '("macro" "property" "parameter" "enumMember" "class"))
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

;;;; ‘Treesitter’
(use-package treesit ; Builtin
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'always)
  :config
  (add-to-list 'treesit-language-source-alist
               '(gitcommit . ("https://github.com/gbprod/tree-sitter-gitcommit"))))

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

(use-package c-ts-mode

  :preface

  (defun a-t/new-cpp-project (name &optional where)
    "Create a new C++ project from the template under \"~/Templates/C++/\"."
    (interactive
     (list
      (read-string "Project name: ")
      (if current-prefix-arg
          (read-directory-name "Create new C++ project under: ")
        "~/Projects")))

    (require 'vc)

    (let* ((new-path (expand-file-name name (file-name-as-directory where)))
           (new-makefile (expand-file-name "Makefile" new-path)))

      (if (file-exists-p new-path)
          (user-error "A file with that name already exists: %s" new-path)

        (copy-directory "~/Templates/C++" new-path nil t)

        (with-temp-buffer
          (insert-file-contents new-makefile)
          (goto-char (point-min))
          (while (search-forward "__PROJECT_NAME__" nil t)
            (replace-match name t t))
          (write-region (point-min) (point-max) new-makefile nil 'silent))

        (let ((default-directory new-path))
          (vc-create-repo 'Git)
          (vc-register (list 'Git (list new-path)))
          (vc-checkin (list new-path) 'Git "chore: initial commit"))

        (message "Created project %s" new-path)
        (dired new-path))))

  :hook
  (c-ts-base-mode . a-t/c-config)

  :config

  (defun a-t/c-config ():
         "Set custom C/C++ options."
         (setopt c-ts-indent-offset 6)
         (setq-local
          compile-command
          (cond
           ((file-exists-p
             (expand-file-name "CMakeLists.txt"
                               default-directory))
            "cmake -S . -B ../build && cmake --build ../build")
           ((and
             (project-current)
             (file-exists-p
              (expand-file-name "CMakeLists.txt"
                                (project-root (project-current)))))
            "cmake -S .. -B ../build && cmake --build ../build")
           (t
            "cd .. && make")))
         (setq-local electric-pair-pairs
                     (cons '(?< . ?>) electric-pair-pairs))
         (electric-indent-local-mode -1)
         (keymap-set c-ts-base-mode-map "C-c C-c" #'compile)
         (keymap-set c-ts-base-mode-map "C-c c" #'compile)))

(use-package python-ts-mode
  :hook
  (python-ts-base-mode . a-t/python-config)
  :config

  (defun a-t/python-config ()
    "Set custom python options."
    (setopt python-indent-guess-indent-offset-verbose nil))

  (defun a-t/python-always-send-main (orig-fun start end &optional send-main msg no-cookie)
    (funcall orig-fun start end t msg no-cookie))

  (advice-add 'python-shell-send-region :around #'a-t/python-always-send-main))

(use-package make-mode
  :hook
  (makefile-mode . a-t/makefile-config)
  :config
  (defun a-t/makefile-config ()
    "Set custom ‘makefile-mode’ options."
    (setq-local outline-regexp "^# \\(?:=== \\|--- \\)")
    (setq-local outline-heading-alist '(("# === " . 1) ("# --- " . 2)))
    (outline-minor-mode)))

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
      (line-count-mode -1)))

  (defun a-t/gdb--configure-special-buffer ()
    "Strip mode-line noise in GDB special buffers."
    (setq-local line-number-mode nil
                column-number-mode nil
                mode-line-format-center nil)
    (line-count-mode -1))

  (defun a-t/gdb--cleanup-source-buffer ()
    "Restore source buffers after GDB exits."
    (when (and (derived-mode-p 'prog-mode)
               (eq gud-minor-mode 'gdbmi))
      (setq-local
       mode-line-format-center (default-value 'mode-line-format-center)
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
  (TeX-electric-macro t)
  :config
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer))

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

;;;; ‘Dired’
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
  (dired-listing-switches "-Agho --group-directories-first")
  (dired-switches-in-mode-line nil)
  (dired-mark-region 'line)
  (dired-dwim-target t)
  (dired-omit-verbose nil)
  (dired-mouse-drag-files 'move)
  (dired-auto-revert-buffer t)
  (dired-dwim-target t)
  (image-dired-external-viewer "xdg-open")
  (dired-movement-style 'cycle-files)
  (dired-kill-when-opening-new-dired-buffer t)
  (dired-omit-files (rx
                     (or (seq bol (? ".") "#")         ;; emacs autosave files
                         (seq bol "." (not (any "."))) ;; dot-files
                         (seq "~" eol))))              ;; backup-files
  :config
  (add-to-list 'dired-omit-extensions ".d")
  (advice-add #'wdired-change-to-wdired-mode
              :after (lambda()
                       (when hl-line-mode
                         (hl-line-mode -1))))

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

;;;; ‘Ibuffer’
(use-package ibuffer
  :bind
  (([remap list-buffers] . ibuffer)
   :map ibuffer-mode-map
   ([remap next-line] . ibuffer-forward-line)
   ([remap previous-line] . ibuffer-backward-line))
  :hook
  (ibuffer-mode . ibuffer-auto-mode)
  :custom
  (ibuffer-display-summary nil)
  (ibuffer-expert t)
  (ibuffer-show-empty-filter-groups nil)
  (ibuffer-old-time 4)
  (ibuffer-human-readable-size t))

;;;; Extensions: ‘ibuffer-project’
(use-package ibuffer-project
  :ensure t
  :after ibuffer
  :hook
  (ibuffer-hook . (lambda ()
                    (setq ibuffer-filter-groups (ibuffer-project-generate-filter-groups))
                    (unless (eq ibuffer-sorting-mode 'project-file-relative)
                      (ibuffer-do-sort-by-project-file-relative))))

  :custom
  (ibuffer-project-use-cache t))

;;;; Extensions: ‘jinx’
(use-package jinx
  :ensure t
  :demand t
  :hook (emacs-startup . global-jinx-mode)
  :init
  (defvar-keymap a-t/jinx-prefix-map
    :doc "Prefix map for jinx commands."
    "M-$" #'jinx-correct
    "M-n" #'jinx-next
    "M-a" #'jinx-correct-all)
  :bind-keymap ("M-$" . a-t/jinx-prefix-map)
  :custom
  (jinx-languages "en_US fr_FR en_US-tech en_US-sci")
  (jinx-camel-modes t)
  :config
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
    "Skip if the text at START forms an absolute path."
    (save-excursion
      (goto-char start)
      (thing-at-point-file-at-point)))

  (push #'a-t/jinx-skip-path-p jinx--predicates)

  (defun a-t/jinx-skip-package-p (start)
    "Skip if the word at START is an installed package name."
    (save-excursion
      (goto-char start)
      (skip-chars-forward "a-zA-Z0-9-")
      (let* ((potential-name
              (downcase (buffer-substring-no-properties start (point))))
             (pkg (intern-soft potential-name)))
        (when (and pkg (featurep pkg))
          (point)))))

  (push #'a-t/jinx-skip-package-p jinx--predicates)

  (defun a-t/jinx-skip-include-p (start)
    "Skip #included header names."
    (save-excursion
      (goto-char start)
      (beginning-of-line)
      (when (and (looking-at (rx bol
                                 (* blank)
                                 "#"
                                 (* blank)
                                 "include"
                                 (* blank)
                                 (any "\"<")))
                 (<= (match-end 0) start))
        (line-end-position))))

  (push #'a-t/jinx-skip-include-p jinx--predicates))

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
      (write-abbrev-file)
      (message "Saved %s as an abbreviation for %s" old-word word)))

  (advice-add 'jinx--correct-replace
              :before #'a-t/jinx-save-correction-as-abbrev))

;;;; Extensions: ‘multiple-cursors’
(use-package multiple-cursors
  ;; There are MC keybindings in the hydras ‘hydra-mc/*’
  :ensure t
  :demand t)

;;; Minibuffer
(use-package minibuffer
  :init
  (defun a-t/hide-completions-cursor ()
  "Set ‘cursor-type’ to nil locally.

Meant to be added to ‘completion-list-mode-hook’."
  (setq-local cursor-type nil))

(defun a-t/prevent-cursor-recentering ()
  "Set ‘scroll-conservatively’ to 101 buffer-locally.

Meant to be added to ‘completion-list-mode-hook’."
  (setq-local scroll-conservatively 101))

(defun a-t/truncate-lines ()
  "Set ‘truncate-lines’ to t buffer-locally.

Meant to be added to ‘completion-list-mode-hook’."
  (setq-local truncate-lines t))

(defun a-t/sort-history-length-alpha (completions)
  "Sort COMPLETIONS by history, then by length, and finally alphabetically."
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

  :bind
  (:map minibuffer-local-completion-map
        ([remap minibuffer-complete-word] . self-insert-command)) ; SPC
  :hook
  (minibuffer-setup . cursor-intangible-mode)
  (completion-list-mode . a-t/hide-completions-cursor)
  (completion-list-mode . a-t/truncate-lines)
  (completion-list-mode . a-t/prevent-cursor-recentering)

  :config
  (minibuffer-depth-indicate-mode 1)
  (minibuffer-electric-default-mode 1)
  (add-to-list 'display-buffer-alist
               '("\\*Completions\\*"
                 (display-buffer-below-selected)
                 (window-height . 13)))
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
  (minibuffer-prompt-properties
   '(read-only t intangible t cursor-intangible t face minibuffer-prompt)))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless partial-completion initials basic)))

(use-package marginalia
  :ensure t
  :custom
  (marginalia-align 'left)
  :init
  (marginalia-mode)
  :config
  (load "~/.config/emacs/marginalia-config.el"))

;;; Search & navigation
(use-package locate
  :bind
  ("M-s c" . locate)
  :custom
  (locate-ls-subdir-switches dired-listing-switches))

(use-package grep
  :preface
  (defun a-t/rg (query &optional directory)
    "Search for QUERY in DIRECTORY with rg.

With prefix arg, prompt for a directory. Otherwise, search in the
‘default-directory’"
    (interactive
     (let* ((dir (if current-prefix-arg
                     (read-directory-name "Directory:" )
                   default-directory))
            (quer (read-string (format "Ripgrep (%s): " (abbreviate-file-name dir)))))
       (list quer dir)))
    (let ((default-directory directory))
      (grep (concat "rg -0 --line-buffered --max-columns=1000 --color=ansi "
                    "--path-separator / --smart-case --no-heading --with-filename "
                    "--line-number --hidden "
                    (shell-quote-argument query)))))
  :bind
  ("M-s r" . a-t/rg)
  :custom
  (grep-use-headings t))

(use-package find-dired
  :bind
  ("M-s d" . find-name-dired)
  ("M-s D" . find-dired-with-command)
  :custom
  (find-ls-option '("-exec ls -ldAgho {} +" . "-ldAgho"))
  (find-dired-refine-function #'a-t/apply-use-icons-dired))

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

  (defun a-t/yas-keymap-disable-p ()
    "Return non-nil when completion-preview should handle TAB."
    (bound-and-true-p completion-preview-active-mode))

  (add-hook 'yas-keymap-disable-hook #'a-t/yas-keymap-disable-p)

  ;; Prevent the *completions* buffer from randomly switching order after first
  ;; triggering it with ‘completion-preview-complete’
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
  :init
  (defun a-t/apply-use-icons-dired ()
    "Toggle `nerd-icons-dired-mode' based on `a-t/use-icons'."
    (nerd-icons-dired-mode (if a-t/use-icons 1 -1)))
  :config
  :hook
  (dired-mode . a-t/apply-use-icons-dired))

(use-package nerd-icons-completion
  :ensure t
  :init
  (nerd-icons-completion-mode)
  :config
  (setf (cdr (assq 'symbol-help nerd-icons-completion-category-icons))
        '(nerd-icons-codicon "nf-cod-arrow_small_right"  nerd-icons-silver))

  (add-to-list 'nerd-icons-completion-category-icons
               '(commit_scope . (nerd-icons-codicon
                                 "nf-cod-surround_with"
                                 git-commit-ts-scope-face)))

  (add-to-list 'nerd-icons-completion-category-icons
               '(commit_type . (nerd-icons-codicon
                                "nf-cod-symbol_keyword"
                                git-commit-ts-type-face)))

  :hook
  (marginalia-mode . nerd-icons-completion-marginalia-setup))

(use-package nerd-icons-grep
  :ensure t
  :after (nerd-icons grep)
  :init
  (nerd-icons-grep-mode))

(use-package nerd-icons-ibuffer
  :ensure t
  :after (ibuffer nerd-icons)
  :hook ibuffer-mode)

(use-package nerd-icons-xref
  :ensure t
  :after (xref nerd-icons)
  :init
  (nerd-icons-xref-mode))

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
                                  (key-str
                                   (if (eq key ? ) "SPC" (char-to-string key))))
                             (format "%3s:%-20s"
                                     (propertize key-str
                                                 'face 'font-lock-builtin-face)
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

  (defhydra hydra-layout (global-map "C-x")
    "Manage frame, window, and buffer layout"
    ("<left>" windmove-left "Move to left window" :column "Movement")
    ("<right>" windmove-right "Move to right window" :column "Movement")
    ("<up>" windmove-up "Move to window above" :column "Movement")
    ("<down>" windmove-down "Move to window below" :column "Movement")

    ("X" split-frame "Split frame" :column "Frames" :color blue)
    ("M" merge-frames "Merge frames" :column "Frames")

    ("k" kill-current-buffer "Kill current buffer" :column "Buffers")
    ("C-f" find-file "Find file" :color blue :column "Buffers")
    ("C-s" save-buffer "Save" :color blue :column "Buffers")
    ("b" switch-to-buffer "Switch to buffer" :color blue :column "Buffers")
    ("d" dired "Dired" :color blue :column "Buffers")
    ("C-d" dired "Dired" :color blue :column "Buffers")

    ("w" hydra-flip-windows/body "Flip windows" :column "Windows" :color blue)
    ("0" delete-window "Delete current window" :color blue :column "Windows")
    ("1" delete-other-windows "Delete other windows" :color blue :column "Windows")
    ("2" split-window-below "Split window below" :column "Windows")
    ("3" split-window-right "Split window to the right" :column "Windows")

    ("q" nil "Quit" :column "Quit")
    ("RET" nil "Quit" :column "Quit"))

  (defhydra hydra-flip-windows()
    "Flip window layout"
    ("<left>" window-layout-flip-leftright "Flip windows horizontally" :column "Horizontal")
    ("<right>" window-layout-flip-leftright "Flip windows horizontally" :column "Horizontal")

    ("<up>" window-layout-flip-topdown "Flip windows vertically" :column "Vertical")
    ("<down>" window-layout-flip-topdown "Flip windows vertically" :column "Vertical")

    ("t" window-layout-transpose "Transpose windows" :column "Other")
    ("c" window-layout-rotate-clockwise "Rotate windows clockwise" :column "Other")
    ("a" window-layout-rotate-anticlockwise "Rotate windows anticlockwise" :column "Other")

    ("b" hydra-layout/body "Back" :column "Back" :color blue)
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
(defcustom a-t/conventional-commit-types
  '("feat" "fix" "docs" "style" "refactor" "perf"
    "test" "build" "ci" "cd" "chore" "revert")
  "List of conventional commit types.")

(use-package magit
  :ensure t
  :init
  :custom
  (vc-follow-symlinks t)
  (magit-diff-use-indicator-faces t)

  :config
  (defun a-t/magit-highlight-conventional-commits ()
    "Highlight conventional commit types and scopes."

    ;; FIXME: factor out this regexp search? It’s reused almost identically in
    ;; the sentinel defined by ‘my/find-conventional-commit-scopes’
    (while (re-search-forward
            (rx (seq
                 (group-n 1
                   (regexp
                    (eval (regexp-opt a-t/conventional-commit-types 'symbols))))
                 (group-n 2
                   (zero-or-one
                    (seq
                     (literal "(")
                     ;; FIXME: use ‘my/get-commit-scopes’
                     (group-n 3 (one-or-more (not (any ")")))))
                    (literal ")")))
                 (zero-or-one (literal "!"))
                 (literal ":")))
            nil t)
      (put-text-property (match-beginning 1)
                         (match-end 1)
                         'font-lock-face 'git-commit-ts-type-face)

      (when-let* ((beg (match-beginning 3)))
        (put-text-property beg
                           (match-end 3)
                           'font-lock-face 'git-commit-ts-scope-face))))

  (add-hook 'magit-log-wash-summary-hook
            #'a-t/magit-highlight-conventional-commits)

  ;; From https://j-e-s-s-e.com/blog/add-conventional-commits-with-scopes-to-your-magit-commit-messages
  (defun my/find-conventional-commit-scopes ()
    "Refresh commit scope cache for the current project async."
    (when-let* ((root (or (magit-toplevel)
                          (when-let* ((project (project-current)))
                            (project-root project))
                          default-directory))
                (cache-dir (expand-file-name ".cache" root))
                (cache-file (expand-file-name "commit-scopes.txt" cache-dir)))
      (let ((existing (gethash root my/commit-scope-processes)))
        (unless (and existing (process-live-p existing))
          (unless (file-exists-p cache-dir)
            (make-directory cache-dir t))
          (let* ((buf (generate-new-buffer " *commit-scope-refresh*"))
                 (proc (make-process
                        :name "commit-scope-refresh"
                        :buffer buf
                        :command (list "git" "--no-pager" "-C" root "log"
                                       "--pretty=format:%s" "-n" "500")
                        :sentinel (lambda (proc _event)
                                    (when (eq (process-status proc) 'exit)
                                      (with-current-buffer (process-buffer proc)
                                        (goto-char (point-min))
                                        (let (scopes)
                                          (while (re-search-forward
                                                  (rx
                                                   (seq
                                                    (regexp (eval (regexp-opt a-t/conventional-commit-types 'symbols)))
                                                    "("
                                                    (group-n 1
                                                      (one-or-more (not (any ")"))))
                                                    ")"))
                                                  nil t)
                                            (dolist (s (split-string (match-string 1) "," t "[ \t]+"))
                                              (push (string-trim s) scopes)))
                                          (write-region
                                           (mapconcat #'identity (delete-dups scopes) "\n")
                                           nil cache-file nil 'silent)))
                                      (kill-buffer (process-buffer proc)))))))
            (puthash root proc my/commit-scope-processes))))))

  (defvar my/commit-scope-processes (make-hash-table :test 'equal)
    "Map of project root -> active commit-scope-refresh process.")

  (defun my/get-commit-scopes ()
    "Return cached scopes, triggering a background refresh for next time."
    (let* ((root (or (magit-toplevel)
                     (when-let* ((project (project-current)))
                       (project-root project))
                     default-directory))
           (cache-file (expand-file-name ".cache/commit-scopes.txt" root)))
      (my/find-conventional-commit-scopes)
      (when (file-exists-p cache-file)
        (with-temp-buffer
          (insert-file-contents cache-file)
          (split-string (buffer-string) "\n" t)))))

  (defun my/conventional-commit-prompt ()
    "Prompt for conventional commit type and scope."
    (if (y-or-n-p "Use conventional commit format? ")
        (let* ((type
                (completing-read
                 "Commit type: "
                 (completion-table-with-metadata a-t/conventional-commit-types
                                                 '((category . commit_type)))
                 nil t))
               (scopes (my/get-commit-scopes))
               (scope
                (completing-read
                 "Scope (optional): "
                 (completion-table-with-metadata scopes
                                                 '((category . commit_scope)))
                 nil nil)))
          (insert type
                  (if (string-empty-p scope) "" (concat "(" scope ")"))
                  ": \n")
          (backward-char))))

  (add-hook 'git-commit-setup-hook #'my/conventional-commit-prompt))

(use-package forge
  :ensure t
  :after magit)

;;;; Extensions: ‘git-commit-ts-mode’
(use-package git-commit-ts-mode
  :ensure t
  :custom
  (git-commit-major-mode 'git-commit-ts-mode)
  :config
  ;; Why is it prog-mode to begin with?
  (derived-mode-set-parent 'git-commit-ts-mode 'text-mode))

;;;; Extensions: ‘expand-region’
(use-package expand-region
  :ensure t
  :custom
  (expand-region-smart-cursor t)
  :config
  (require 'cc-mode-expansions)
  (er/enable-mode-expansions 'c-ts-base-mode #'er/add-cc-mode-expansions))

;;; ‘Gnus’
(load "~/.config/emacs/gnus-config.el")

;;;; Extensions: ‘elfeed’
(load "~/.config/emacs/elfeed-config")

;;;; Extensions: ‘page-break-line’
(use-package page-break-lines
  :ensure t
  :init
  (global-page-break-lines-mode)
  :custom
  (page-break-lines-max-width fill-column)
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

;;;; Extensions: ‘auto-capitalize’
(use-package auto-capitalize ; From user-lisp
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
               source-directory))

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

;;;; Misc: ‘man’
(use-package man
  :custom
  (Man-notify-method 'aggressive)
  (Man-width-max 80))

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
