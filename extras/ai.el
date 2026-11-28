;;; -*- lexical-binding: t -*-
;;;
;;; Extra config: AI chat in a side window
;;;
;;; Nothing loads until you press C-S-i. API keys come from environment
;;; variables: GEMINI_API_KEY, ANTHROPIC_API_KEY, OPENAI_API_KEY.
;;; Change the model in the chat with C-c m (the gptel menu).

(defun ai/key (name)
  "Return a function that reads the API key from variable NAME."
  (lambda () (getenv name)))

(use-package gptel
  :defer t
  :bind (:map gptel-mode-map
              ("C-<return>" . gptel-send)
              ("C-c m" . gptel-menu))
  :config
  (setq gptel-api-key (ai/key "OPENAI_API_KEY"))
  (gptel-make-anthropic "Claude" :stream t :key (ai/key "ANTHROPIC_API_KEY"))
  ;; Gemini is the default. Put another backend here to change that.
  (setq gptel-backend
        (gptel-make-gemini "Gemini" :stream t :key (ai/key "GEMINI_API_KEY")))
  (setq gptel-model (car (gptel-backend-models gptel-backend))))

(add-to-list 'display-buffer-alist
             '("\\*AI\\*"
               (display-buffer-in-side-window)
               (side . right)
               (window-width . 0.35)))

(defun ai/toggle-chat ()
  "Show or hide the AI chat. A selected region goes into the prompt."
  (interactive)
  (if-let* ((win (get-buffer-window "*AI*")))
      (delete-window win)
    (let ((code (when (use-region-p)
                  (buffer-substring-no-properties (region-beginning) (region-end)))))
      (require 'gptel)
      (pop-to-buffer (gptel "*AI*"))
      (goto-char (point-max))
      (when code
        (insert "\n```\n" code "\n```\n")))))

(keymap-set vscode-keys-mode-map "C-S-i" #'ai/toggle-chat)
