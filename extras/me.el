(split-window-horizontally)
(display-time-mode -1)

(require 'project)
(savehist-mode 1)

(setopt project-known-project-roots
        '("~/repos/github.com/axvg/books/"
          "~/repos/github.com/axvg/projects/"
          "~/repos/github.com/axvg/sandbox/"
          "~/repos/github.com/axvg/courses/"))

(add-hook 'emacs-startup-hook
          (lambda ()
            (dolist (dir '("~/repos/github.com/axvg/projects/"
                           "~/repos/github.com/axvg/books/"
                           "~/repos/github.com/axvg/sandbox/"
                           "~/repos/github.com/axvg/courses/"))
              (when (file-directory-p dir)
                (project-remember-projects-under dir)))))

(setopt custom-safe-themes t)
(use-package modus-themes
  :ensure t
  :config
  (load-theme 'modus-vivendi-deuteranopia :no-confirm-loading))

;; some tabs
(use-package centaur-tabs
  :ensure t
  :demand
  :config
  (centaur-tabs-mode t)
  :bind
  ("C-<prior>" . centaur-tabs-backward)
  ("C-<next>" . centaur-tabs-forward))

;; https://protesilaos.com/codelog/2024-11-28-basic-emacs-configuration/

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file :no-error-if-file-is-missing)

(defun me/keyboard-quit-dwim ()
  "Do-What-I-Mean behaviour for a general `keyboard-quit'."
  (interactive)
  (cond
   ((region-active-p)
    (keyboard-quit))
   ((derived-mode-p 'completion-list-mode)
    (delete-completion-window))
   ((> (minibuffer-depth) 0)
    (abort-recursive-edit))
   (t
    (keyboard-quit))))

(define-key global-map (kbd "C-g") #'me/keyboard-quit-dwim)

(defun me/toggle-window-transparency ()
	"Toggle frame's background transparency."
	(interactive)
	(let* ((desired-alpha 80))
	(set-frame-parameter nil 'alpha-background
		(if (not (frame-parameter nil 'alpha-background))
			desired-alpha))))


(defun my/duplicate-line ()
  "Duplicate current line below."
  (interactive)
  (save-excursion
    (let ((line (thing-at-point 'line t)))
      (end-of-line)
      (newline)
      (insert line))))

(global-set-key (kbd "C-c d") #'my/duplicate-line)

(global-hl-line-mode -1)

(defun run-bash ()
      (interactive)
      (let ((shell-file-name "C:\\Program Files\\Git\\bin\\bash.exe"))
            (shell "*bash*")))

(defun run-cmdexe ()
      (interactive)
      (let ((shell-file-name "cmd.exe"))
            (shell "*cmd.exe*")))

(defun run-powershell ()
  "Run powershell"
  (interactive)
  (async-shell-command "c:/windows/system32/WindowsPowerShell/v1.0/powershell.exe -Command -"
               nil
               nil))

(fset 'yes-or-no-p 'y-or-n-p)

(add-hook 'prog-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'delete-trailing-whitespace nil t)))

(setopt display-line-numbers-type 'relative)

;; Popup completions automatically (Corfu) similar to VS Code/Notepad++
(with-eval-after-load 'corfu
  (setq corfu-auto t
        corfu-auto-delay 0.2
        corfu-auto-prefix 2))

;; Limit dabbrev to the current buffer for buffer-word suggestions
(with-eval-after-load 'cape
  (setq cape-dabbrev-check-other-buffers nil))


(defun me/move-line-up ()
  "Mueve la línea/selección 1 arriba."
  (interactive)
  (let ((col (current-column)))
    (transpose-lines 1)
    (forward-line -2)
    (move-to-column col)))

(defun me/move-line-down ()
  "Mueve la línea/selección 1 abajo."
  (interactive)
  (let ((col (current-column)))
    (forward-line 1)
    (transpose-lines 1)
    (forward-line -1)
    (move-to-column col)))

(keymap-global-set "C-S-<down>" #'my/duplicate-line) ; Shift+Ctrl+↓ duplica abajo
(keymap-global-set "C-S-<up>"   #'my/duplicate-line) ; idem arriba si lo prefieres

(keymap-global-set "C-/" #'comment-line)

(keymap-global-set "C-S-k" #'kill-whole-line)

;; search word in buffer
;; C-s
;; C-s next, C-r prev

;; search word in project
;; C-c p g