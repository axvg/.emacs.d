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