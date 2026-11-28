;;; -*- lexical-binding: t -*-
;;;
;;; Extra config: VS Code keys, light UI, ctags navigation
;;;
;;; Needs extras/base.el and extras/dev.el. Key list is in HOTKEYS.md.

;;; Contents:
;;;
;;;  - Speed
;;;  - Look
;;;  - Editing packages
;;;  - Tabs and file tree
;;;  - Languages
;;;  - Navigation: ctags first, Eglot on demand
;;;  - Commands
;;;  - Keys

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Speed
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setq read-process-output-max (* 4 1024 1024)
      process-adaptive-read-buffering nil
      inhibit-compacting-font-caches t
      fast-but-imprecise-scrolling t
      redisplay-skip-fontification-on-input t
      vc-handled-backends '(Git))

(when (eq system-type 'windows-nt)
  (setq w32-pipe-read-delay 0
        w32-pipe-buffer-size (* 64 1024)
        w32-get-true-file-attributes nil))

;; Git status checks on a timer are slow on Windows
(setopt auto-revert-check-vc-info nil)

;; Bedrock redraws a clock each second
(display-time-mode -1)

;; Bedrock sets the GC limit back to 800 kB at the end of init.el
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 32 1024 1024))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Look
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defvar vscode/fonts '("TX-02" "Berkeley Mono" "Cascadia Code" "Consolas")
  "Fonts to try, best first.")

(defvar vscode/font-height 140
  "Font size in 1/10 pt.")

(when (display-graphic-p)
  (when-let* ((font (seq-find (lambda (f) (find-font (font-spec :family f)))
                              vscode/fonts)))
    (set-face-attribute 'default nil :family font :height vscode/font-height)))

(remove-hook 'after-init-hook 'help-quick)
(setopt inhibit-splash-screen t)
(setopt use-short-answers t)
(setopt indent-tabs-mode nil)
(setopt scroll-conservatively 101)
(setopt scroll-margin 3)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Editing packages
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package multiple-cursors
  :defer t
  :custom
  (mc/always-run-for-all t))

(use-package move-dup
  :defer t)

(use-package diff-hl
  :config
  (global-diff-hl-mode))

(recentf-mode)

;; The completion popup opens while you type
(with-eval-after-load 'corfu
  (setopt corfu-auto t)
  (setopt corfu-auto-delay 0.15)
  (setopt corfu-auto-prefix 2)
  (keymap-unset corfu-map "SPC"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Tabs and file tree
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setopt tab-line-new-button-show nil)
(setopt tab-line-exclude-modes
        '(completion-list-mode dired-sidebar-mode eshell-mode))
(global-tab-line-mode)

;; Icons use the font "Symbols Nerd Font Mono"
(use-package nerd-icons-dired
  :if (display-graphic-p)
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package dired-sidebar
  :commands (dired-sidebar-toggle-sidebar)
  :custom
  (dired-sidebar-theme 'none)
  (dired-sidebar-width 30)
  (dired-sidebar-should-follow-file t))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Languages
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Grammars compile with gcc the first time a file type opens
(setopt treesit-auto-install-grammar 'always)

(use-package odin-ts-mode
  :vc (:url "https://github.com/Sampie159/odin-ts-mode")
  :mode "\\.odin\\'"
  :init
  (add-to-list 'treesit-language-source-alist
               '(odin "https://github.com/tree-sitter-grammars/tree-sitter-odin"))
  :config
  (unless (treesit-language-available-p 'odin)
    (treesit-install-language-grammar 'odin)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Navigation: ctags first, Eglot on demand
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Emacs has its own ctags.exe, so prefer the scoop path of Universal Ctags
(defvar vscode/ctags-dir
  (expand-file-name "scoop/apps/universal-ctags/current/" (getenv "USERPROFILE"))
  "Folder with Universal Ctags on Windows.")

;; Universal Ctags has no Odin parser. It reads rule files from ~/.ctags.d
(let ((rules (expand-file-name "~/.ctags.d/odin.ctags")))
  (unless (file-exists-p rules)
    (make-directory (file-name-directory rules) t)
    (copy-file (locate-user-emacs-file "extras/odin.ctags") rules)))

(use-package citre
  :init
  (require 'citre-config)
  :custom
  (citre-default-create-tags-file-location 'global-cache)
  (citre-edit-ctags-options-manually nil)
  (citre-auto-enable-citre-mode-modes '(prog-mode))
  :config
  ;; Citre writes a bad recipe if its cache folder does not exist yet
  (make-directory citre-tags-file-global-cache-dir t)
  (when (file-directory-p vscode/ctags-dir)
    (setopt citre-ctags-program (expand-file-name "ctags.exe" vscode/ctags-dir))
    (setopt citre-readtags-program (expand-file-name "readtags.exe" vscode/ctags-dir))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Commands
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Eglot loads on demand, so C-. needs this to find its command
(autoload 'eglot-code-actions "eglot" nil t)

(defun vscode/eglot-p ()
  "Return non-nil when a language server manages this buffer."
  (and (fboundp 'eglot-managed-p) (eglot-managed-p)))

(defun vscode/goto-definition ()
  "Go to the definition. Make the tags file first if there is none."
  (interactive)
  (if (or (vscode/eglot-p)
          (bound-and-true-p citre-mode)
          (derived-mode-p 'emacs-lisp-mode))
      (call-interactively #'xref-find-definitions)
    ;; ctags runs in the background, so the jump needs a second key press
    (citre-update-this-tags-file)
    (citre-mode 1)
    (message "Tags file is in work. Press F12 again.")))

(defun vscode/rename ()
  "Rename with the language server, or replace in the project."
  (interactive)
  (call-interactively
   (if (vscode/eglot-p) #'eglot-rename #'project-query-replace-regexp)))

(defun vscode/format ()
  "Format with the language server, or indent the buffer."
  (interactive)
  (if (vscode/eglot-p)
      (eglot-format-buffer)
    (indent-region (point-min) (point-max))))

(defun vscode/new-file ()
  "Open an empty buffer."
  (interactive)
  (switch-to-buffer (generate-new-buffer "untitled")))

(defun vscode/settings ()
  "Open this file."
  (interactive)
  (find-file (locate-user-emacs-file "extras/vscode.el")))

(defun vscode/escape ()
  "Stop the current action and remove extra cursors."
  (interactive)
  (if (bound-and-true-p multiple-cursors-mode)
      (mc/keyboard-quit)
    (keyboard-quit)))

(defun vscode/toggle-terminal ()
  "Show or hide Eshell at the bottom."
  (interactive)
  (if-let* ((win (get-buffer-window "*eshell*")))
      (delete-window win)
    (let ((default-directory (if-let* ((pr (project-current)))
                                 (project-root pr)
                               default-directory)))
      (select-window
       (display-buffer (save-window-excursion (eshell))
                       '(display-buffer-at-bottom (window-height . 0.3)))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Keys
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; A minor mode map wins over major mode maps. `cua-mode' in init.el
;; already gives C-c, C-x, C-v and C-z.
(defvar-keymap vscode-keys-mode-map
  ;; Files
  "C-s"   #'save-buffer
  "C-S-s" #'write-file
  "C-o"   #'find-file
  "C-n"   #'vscode/new-file
  "C-S-n" #'make-frame
  "C-w"   #'kill-current-buffer
  "C-r"   #'consult-recent-file
  "C-,"   #'vscode/settings
  ;; Find
  "C-f"   #'isearch-forward
  "C-S-h" #'query-replace
  "C-S-f" #'consult-ripgrep
  "C-p"   #'project-find-file
  "C-S-p" #'execute-extended-command
  "<f1>"  #'execute-extended-command
  "C-S-o" #'consult-imenu
  "C-t"   #'xref-find-apropos
  ;; Edit
  "C-a"   #'mark-whole-buffer
  "C-y"   #'undo-redo
  "C-S-z" #'undo-redo
  "C-/"   #'comment-line
  "C-S-k" #'kill-whole-line
  "C-d"   #'mc/mark-next-like-this-word
  "C-S-l" #'mc/mark-all-like-this
  "M-<down-mouse-1>" nil
  "M-<mouse-1>" #'mc/add-cursor-on-click
  "M-<up>"     #'move-dup-move-lines-up
  "M-<down>"   #'move-dup-move-lines-down
  "M-S-<up>"   #'move-dup-duplicate-up
  "M-S-<down>" #'move-dup-duplicate-down
  "<escape>"   #'vscode/escape
  ;; Code
  "<f12>"   #'vscode/goto-definition
  "S-<f12>" #'xref-find-references
  "M-<left>" #'xref-go-back
  "M-<right>" #'xref-go-forward
  "<f2>"    #'vscode/rename
  "C-."     #'eglot-code-actions
  "M-F"     #'vscode/format
  "<f8>"    #'flymake-goto-next-error
  "S-<f8>"  #'flymake-goto-prev-error
  "C-c l"   #'eglot
  "C-c t"   #'citre-update-this-tags-file
  ;; Windows, tabs, panels
  "C-b"     #'dired-sidebar-toggle-sidebar
  "C-`"     #'vscode/toggle-terminal
  "C-S-g"   #'magit-status
  "C-\\"    #'split-window-right
  "<f6>"    #'other-window
  "C-<tab>"   #'tab-line-switch-to-next-tab
  "C-S-<tab>" #'tab-line-switch-to-prev-tab
  "C-<next>"  #'tab-line-switch-to-next-tab
  "C-<prior>" #'tab-line-switch-to-prev-tab
  "C-="     #'global-text-scale-adjust
  "C--"     #'global-text-scale-adjust
  "C-0"     #'global-text-scale-adjust)

(define-minor-mode vscode-keys-mode
  "VS Code keys in this buffer."
  :keymap vscode-keys-mode-map)

(define-globalized-minor-mode global-vscode-keys-mode vscode-keys-mode
  (lambda () (unless (minibufferp) (vscode-keys-mode 1))))

(global-vscode-keys-mode)

;; Bedrock puts window moves on C-<arrow>. VS Code moves by word there.
(windmove-mode -1)

(keymap-set minibuffer-local-map "<escape>" #'abort-minibuffers)

;; Find works like the VS Code find box
(keymap-set isearch-mode-map "C-f" #'isearch-repeat-forward)
(keymap-set isearch-mode-map "<return>" #'isearch-repeat-forward)
(keymap-set isearch-mode-map "S-<return>" #'isearch-repeat-backward)
(keymap-set isearch-mode-map "<escape>" #'isearch-exit)
(keymap-set isearch-mode-map "C-v" #'isearch-yank-kill)
