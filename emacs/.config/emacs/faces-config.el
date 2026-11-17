;;; -*- lexical-binding: t -*-

(defface a-t-font-lock-auto '((t (:inherit font-lock-type-face :slant italic :weight bold)))
  "Custom face for the C++ ‘auto’ keyword.")

(modus-themes-with-colors
  (defface a-t-author `((t (:foreground ,accent-1)))
    "Face for author of an article in the gnus summary buffer.")

  (defface a-t-date `((t (:foreground ,date-common)))
    "Face for the date in the gnus summary buffer.")

  (defface a-t-dummy `((t (:foreground ,fg-alt :slant italic)))
    "Face for dummy articles in the gnus summary buffer.")

  (defface a-t-dir-face `((t (:foreground ,cursor)))
    "Face for directories.")

  (defface a-t-git-subject-prefix
    `((t (:foreground ,err :weight bold :inherit error)))
    "Face for conventional commit prefixes, such as \"fixup!\" or \"amend!\"."))

(setq gnus-face-1 'a-t-date
      gnus-face-2 'a-t-author
      gnus-face-3 'a-t-dummy)

(add-hook 'c++-ts-mode-hook
          (lambda()
            (nconc treesit-font-lock-settings
                   (treesit-font-lock-rules
                    :language 'cpp
                    :feature 'keyword
                    :override t
                    '((auto) @a-t-font-lock-auto)))))

(add-hook 'prog-mode-hook
          (lambda()
            (when (and
                   ;; When the current buffer is a treesitter buffer...
                   (treesit-parser-list)
                   ;; ... and we haven’t done this already
                   (not (memq 'function (nth 2 treesit-font-lock-feature-list))))
              (push 'function
                    (nth 2 treesit-font-lock-feature-list)) ; third entry
              (treesit-font-lock-recompute-features))))

(add-hook 'git-commit-ts-mode-hook
          (lambda ()
            (nconc treesit-font-lock-settings
                   (treesit-font-lock-rules
                    :language 'gitcommit
                    :feature 'prefix
                    :override t
                    '((subject (subject_prefix) @a-t-git-subject-prefix))))
            (treesit-font-lock-recompute-features)))

(defun a-t/set-custom-faces ()

  (set-face-attribute 'default nil :height 120 :family "GeistMono Nerd Font Mono")

  (when (display-graphic-p)
    (set-face-attribute 'variable-pitch nil :height 120 :family "Geist Nerd Font Propo"))

  (modus-themes-with-colors
    (set-face-attribute 'highlight nil
                        :foreground (if (eq (frame-parameter nil 'background-mode) 'dark)
                                        bg-main
                                      fg-main)
                        :background (if (eq (frame-parameter nil 'background-mode) 'dark)
                                        fg-main
                                      bg-active))

    (set-face-attribute 'a-t-dir-face nil :foreground cursor)
    (set-face-attribute 'a-t-author   nil :foreground accent-1)
    (set-face-attribute 'a-t-date     nil :foreground date-common)
    (set-face-attribute 'a-t-dummy    nil :foreground fg-alt)

    (set-face-attribute 'mode-line          nil :box nil :underline nil :family "GeistMono Nerd Font Propo")
    (set-face-attribute 'mode-line-active   nil :box nil :underline nil :family "GeistMono Nerd Font Propo")
    (set-face-attribute 'mode-line-inactive nil :box nil :underline nil :family "GeistMono Nerd Font Propo")

    (set-face-attribute 'vc-state-base   nil :inherit 'variable-pitch :slant 'normal)
    (set-face-attribute 'vc-edited-state nil :inherit 'variable-pitch :slant 'italic)
    (set-face-attribute 'vc-locked-state nil :inherit 'variable-pitch :slant 'normal)

    (set-face-attribute 'font-lock-property-use-face  nil :foreground fg-alt)
    (set-face-attribute 'font-lock-variable-use-face  nil :foreground fg-main))

  (with-eval-after-load 'page-break-lines
    (set-fontset-font "fontset-default"
                      (cons page-break-lines-char page-break-lines-char)
                      (face-attribute 'default :family)))

  (with-eval-after-load 'hl-line
    (set-face-attribute 'hl-line nil :background (face-background 'completions-highlight)))

  (with-eval-after-load 'csv-mode
    (set-face-attribute 'csv-separator-face nil :foreground (face-foreground 'escape-glyph)))

  (with-eval-after-load 'vertico
    (set-face-attribute 'vertico-current nil :background (face-background 'completions-highlight) :weight 'normal))

  (with-eval-after-load 'consult
    (modus-themes-with-colors
      (set-face-attribute 'consult-highlight-match nil :background bg-cyan-subtle :weight 'bold)
      (set-face-attribute 'match nil :background bg-cyan-subtle :weight 'bold)
      (set-face-attribute 'consult-file nil :foreground (face-foreground 'shadow))))

  (with-eval-after-load 'eglot
    (modus-themes-with-colors
      (set-face-attribute 'eglot-mode-line                       nil :weight 'regular :foreground 'unspecified)
      (set-face-attribute 'eglot-semantic-macro                  nil :weight 'bold :foreground fg-alt)
      (set-face-attribute 'eglot-semantic-static                 nil :slant 'italic :weight 'normal :foreground 'unspecified :inherit nil)
      (set-face-attribute 'eglot-semantic-parameter              nil :foreground blue-faint)
      (set-face-attribute 'eglot-highlight-symbol-face           nil :underline nil :weight 'extra-bold :inherit nil)
      (set-face-attribute 'eglot-diagnostic-tag-unnecessary-face nil :underline `(:style wave :color ,(face-foreground 'font-lock-warning-face)))))

  (with-eval-after-load 'org
    (set-face-attribute 'org-link                  nil :foreground "royal blue" :underline t)
    (set-face-attribute 'org-document-info         nil :foreground "dark orange")
    (set-face-attribute 'org-block                 nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-code                  nil :inherit '(shadow fixed-pitch))
    (set-face-attribute 'org-document-info-keyword nil :inherit '(shadow fixed-pitch))
    (set-face-attribute 'org-level-1               nil :inherit 'outline-1 :height 1.7)
    (set-face-attribute 'org-level-2               nil :inherit 'outline-2 :height 1.6)
    (set-face-attribute 'org-level-3               nil :inherit 'outline-3 :height 1.5)
    (set-face-attribute 'org-level-4               nil :inherit 'outline-4 :height 1.4)
    (set-face-attribute 'org-level-5               nil :inherit 'outline-5 :height 1.2)
    (set-face-attribute 'org-meta-line             nil :inherit '(font-lock-comment-face fixed-pitch))
    (set-face-attribute 'org-property-value        nil :inherit 'fixed-pitch)
    (set-face-attribute 'org-special-keyword       nil :inherit '(font-lock-comment-face fixed-pitch))
    (set-face-attribute 'org-table                 nil :inherit 'fixed-pitch :foreground (if (eq (frame-parameter nil 'background-mode) 'light)
                                                                                             "#3c534a"
                                                                                           "#83a598"))
    (set-face-attribute 'org-tag                   nil :inherit '(shadow fixed-pitch) :weight 'bold :height 0.8)
    (set-face-attribute 'org-verbatim              nil :inherit '(shadow fixed-pitch)))

  (with-eval-after-load 'olivetti
    (set-face-attribute 'olivetti-fringe nil :background "gray50"))

  (with-eval-after-load 'apropos
    (modus-themes-with-colors
      (set-face-attribute 'apropos-keybinding nil :foreground keybind :underline nil :inherit '(bold modus-themes-fixed-pitch))))

  (with-eval-after-load 'gnus-art
    (set-face-attribute 'gnus-header-from    nil :foreground (face-foreground 'a-t-author))
    (set-face-attribute 'gnus-header-subject nil :foreground (face-foreground 'font-lock-keyword-face)))

  (with-eval-after-load 'dired
    (set-face-attribute 'dired-header    nil :foreground (face-foreground 'font-lock-builtin-face))
    (set-face-attribute 'dired-directory nil :foreground (face-foreground 'a-t-dir-face)))

  (with-eval-after-load 'diredfl
    (modus-themes-with-colors
      (set-face-attribute 'diredfl-dir-name               nil :foreground (face-foreground 'a-t-dir-face))
      (set-face-attribute 'diredfl-dir-heading            nil :foreground (face-foreground 'font-lock-builtin-face))
      (set-face-attribute 'diredfl-file-suffix            nil :foreground fg-main)
      (set-face-attribute 'diredfl-compressed-file-suffix nil :foreground (face-foreground 'diredfl-compressed-file-name))))

  (with-eval-after-load 'nerd-icons-completion
    (set-face-attribute 'nerd-icons-completion-dir-face nil :foreground (face-foreground 'a-t-dir-face)))

  (with-eval-after-load 'git-commit-ts-mode
    (modus-themes-with-colors
      (set-face-attribute 'git-commit-summary                     nil :inherit 'bold :foreground (face-foreground 'default))
      (set-face-attribute 'git-commit-nonempty-second-line        nil :weight 'bold)
      (set-face-attribute 'git-commit-overlong-summary            nil :weight 'bold :foreground (face-foreground 'font-lock-warning-face))

      (set-face-attribute 'git-commit-ts-title-face               nil :inherit 'git-commit-summary)
      (set-face-attribute 'git-commit-ts-prefix-face              nil :inherit nil :foreground (face-foreground 'default))
      (set-face-attribute 'git-commit-ts-change-face              nil :inherit 'font-lock-comment-face)
      (set-face-attribute 'git-commit-ts-punctuation-special-face nil :inherit 'error)
      (set-face-attribute 'git-commit-ts-scope-face               nil :slant 'normal :inherit 'font-lock-doc-face)
      (set-face-attribute 'git-commit-ts-type-face                nil :foreground gold :weight 'bold)))

  (with-eval-after-load 'magit
    (set-face-attribute 'magit-keyword-squash nil :foreground (face-foreground 'a-t-git-subject-prefix)))

  (with-eval-after-load 'pulsar
    (setopt pulsar-tty-color (if (eq frame-background-mode 'dark)
                                 season-dim
                               season-bright)))

  (with-eval-after-load 'ibuffer
    (setopt ibuffer-filter-group-name-face 'font-lock-builtin-face)))

(add-hook 'modus-themes-after-load-theme-hook #'a-t/set-custom-faces)

(if (daemonp)
    (add-hook 'after-make-frame-functions
              (defun a-t/faces-init-daemon (frame)
                (with-selected-frame frame
                  (a-t/set-custom-faces))
                (remove-hook 'after-make-frame-functions
                             #'a-t/faces-init-daemon)
                (fmakunbound 'a-t/faces-init-daemon)))
  (a-t/set-custom-faces))
