;;; mod-old-completion.el --- TODO                       -*- lexical-binding: t; -*-

;; Copyright (C) 2026  lispcat

;; Author: lispcat <187922791+lispcat@users.noreply.github.com>
;; Keywords: local

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; TODO

;;; Code:

;;;; UI:

;;;;; Vertico:

(-setup vertico
  (:option vertico-cycle t             ; cycle for `vertico-next/previous'
           vertico-count 10            ; Show more candidates (def 10)
           vertico-scroll-margin 3     ; Different scroll margin (def 2)
           vertico-resize 'grow-only)  ; Grow/shrink minibuffer (def 'grow-only)
  (:option
   ;; adds a menu in the minibuffer to switch display modes
   context-menu-mode t

   ;; Support opening new minibuffers from inside existing minibuffers.
   enable-recursive-minibuffers t

   ;; hide commands in M-x that do not work in the current mode.
   read-extended-command-predicate #'command-completion-default-include-p

   ;; do not allow the cursor in the minibuffer prompt
   minibuffer-prompt-properties '(read-only t cursor-intangible t
                                            face minibuffer-prompt))

  ;; enable
  (vertico-mode 1)

  (:global "C-M-c" #'completion-at-point)

  ;; prefix TAB completion
  (keymap-set vertico-map "<backtab>" #'minibuffer-complete)

  ;; Prompt indicator for `completing-read-multiple'.
  (when (< emacs-major-version 31)
    (advice-add #'completing-read-multiple :filter-args
                (lambda (args)
                  (cons (format "[CRM%s] %s"
                                (string-replace "[ \t]*" "" crm-separator)
                                (car args))
                        (cdr args)))))

  ;; --- Multiform mode ---

  ;; enable multiform
  (vertico-multiform-mode)

  ;; per command; form: ((cmd config..) ..)
  (setq vertico-multiform-commands
        `((consult-imenu buffer)
          (consult-outline buffer)))

  ;; per completion category
  (setq vertico-multiform-categories
        `((reverse (vertico-resize . 'grow-only)))))

;;;;; Candidate icons:

;; (-setup nerd-icons-corfu
;;   (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(-setup kind-icon
  (:load-after corfu)
  (:when-loaded
    (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter)

    ;; blend background
    (:option kind-icon-blend-background t
             kind-icon-default-face 'corfu-default)

    ;; update background after theme change
    (add-hook '+after-enable-theme-hook #'kind-icon-reset-cache)))

;;;;; Marginalia

(-setup marginalia
  (marginalia-mode 1)
  (:with-map minibuffer-local-map
    (:bind "M-A" marginalia-cycle))
  (:with-map completion-list-mode-map
    (:bind "M-A" marginalia-cycle)))


;;;; Orderless (completion style)

;; A better completion style.

(-setup orderless
  (:option completion-styles '(orderless basic)
           completion-category-defaults nil
           completion-category-overrides '((file (styles partial-completion)))

           ;; Make partial-completion work like substring
           completion-pcm-leading-wildcard t

           ;; Set style
           orderless-matching-styles '(orderless-prefixes orderless-regexp)
           ;; orderless-matching-styles '(orderless-flex orderless-regexp)

           ;; Dispatchers:
           ;; % : ignore diacritics
           ;; ! : not
           ;; & : annotation
           ;; , : initialim (first letter of every word)
           ;; = : literal
           ;; ^ : literal prefix
           ;; ~ : flex
           orderless-affix-dispatch-alist
           '((?% . char-fold-to-regexp)
             (?! . orderless-not)
             (?& . orderless-annotation)
             (?, . orderless-initialism)
             (?= . orderless-literal)
             (?^ . orderless-literal-prefix)
             (?~ . orderless-flex))))


;;;; Embark (minibuffer actions)

;; Invoke relevant commands on the thing at point.
;; https://github.com/oantolin/embark

(-setup embark
  ;; DWIM binds (very useful)
  (:global "C-." ri/embark-act-or-dwim ; univ-arg for dwim
           "C-," embark-dwim)

  ;; use completing-read ui for key help
  (setq prefix-help-command #'embark-prefix-help-command)

  ;; Show the Embark target at point via Eldoc. You may adjust the
  ;; Eldoc strategy, if you want to see the documentation from
  ;; multiple providers. Beware that using this can be a little
  ;; jarring since the message shown in the minibuffer can be more
  ;; than one line, causing the modeline to move up and down:
  ;; (add-hook 'eldoc-documentation-functions #'embark-eldoc-first-target)
  ;; (setq eldoc-documentation-strategy #'eldoc-documentation-compose-eagerly)

  ;; custom wrapper around embark-act to support dwim
  (defun ri/embark-act-or-dwim (arg)
    (interactive "P")
    (if current-prefix-arg
        (embark-dwim)
      (embark-act)))

  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

;;;;; consult integration:

;; consult-grep/ripgrep results -> results buffer.
;; - Note: The `embark-export' ("E") is extremely useful. Given a set of
;; candidates, you can export them to a specialized buffer, unlocking more
;; advanced and efficient editing workflows. 

(-setup embark-consult
  (:load-after embark consult)
  (:when-loaded
    (add-hook 'embark-collect-mode-hook #'consult-preview-at-point-mode)))

;;;; in-buffer completion:

;; - TODO: better snippet expansion:
;; https://github.com/rksm/emacs-rust-config/blob/7bab38c9f6a71ec03a6a621fde3488a23f17aec1/init.el#L80-L129

;;;;; Corfu

;; - TODO: [[https://github.com/minad/corfu/wiki#same-key-used-for-both-the-separator-and-the-insertion][same key for separator + insertion]]
;; - TODO: [[https://github.com/minad/corfu/wiki#tab-and-go-completion][tab-n-go completion]]

(-setup corfu
  (:require-self)
  (:option corfu-cycle t                ; cycle
           corfu-on-exact-match nil     ; on exact match, do nothing
           corfu-auto t                 ; auto popup
           ;; corfu-preselect 'prompt
           corfu-preselect 'first
           corfu-preview-current 'insert
           ;; corfu-preview-current 't
           corfu-auto-delay 0.15)

  (:with-map corfu-map
    (:bind
     "TAB" #'corfu-next
     [tab] #'corfu-next
     "S-TAB" #'corfu-previous
     [backtab] #'corfu-previous
     ;; "TAB" #'corfu-expand
     ;; [tab] #'corfu-expand
     ;; "TAB" #'corfu-insert
     ;; [tab] #'corfu-insert

     ;; temp
     ;; "TAB" #'corfu-complete
     ;; [tab] #'corfu-complete
     ;; "M-TAB" #'corfu-insert ; use for tempel next?
     ;; [M-tab] #'corfu-insert
     ;; "S-TAB" #'corfu-insert
     ;; [backtab] #'corfu-insert
     "S-<return>" #'corfu-insert

     ;; unbind C-n and C-p
     "C-n" nil
     "C-p" nil
     [remap previous-line] nil
     [remap next-line] nil

     ;; avy-style select
     "M-;" #'corfu-quick-complete

     ;; prevent M-TAB from opening another completion
     ;; "M-TAB" nil

     ;; ;; make S-RET insert
     ;; "S-RET" #'corfu-insert

     ;; make RET do nothing
     "RET" nil
     "C-<return>" nil

     ;; easier complete and expand appropriate
     ;; "C-<return>" #'corfu-complete
     ))

  ;; enable
  (global-corfu-mode)

  ;; optional modes
  (corfu-history-mode)                  ; sort by recent and freq
  (corfu-popupinfo-mode)                ; show docs to the right

  ;; avy-style completion
  (:with-map corfu-map
    (:bind "M-;" #'corfu-quick-complete))
  (:with-feature corfu-quick
    (:option corfu-quick1 "aoeuidhtns"
             corfu-quick2 "aoeuidhtns"))

  (:option
   ;; cycle only if few candidates
   ;; FIX: disabled since tempel wont show previews
   completion-cycle-threshold 10
   ;; completion-cycle-threshold nil

   ;; make TAB indent or complete
   tab-always-indent 'complete

   ;; disable ispell completion function (`cape-dict' better)
   text-mode-ispell-word-completion nil

   ;; decrease time for corfu popupinfo
   corfu-popupinfo-delay '(1.5 . 0.5)))


;;;;; Company (Disabled)

;; An in-buffer completion framework.
;; Disabled in favor of [[corfu][corfu]].

(-setup company
  :disabled

  (:with-map company-active-map
    (:bind "<return>" nil
           "C-n" nil
           "C-p" nil
           "C-s" company-filter-candidates))
  (:option company-backends '(company-dabbrev company-files) ; the default, overrides below
           company-transformers nil
           lsp-completion-provider :none
           company-idle-delay 0.1
           company-selection-wrap-around t
           company-minimum-prefix-length 1
           company-dabbrev-downcase nil
           company-search-regexp-function
           'company-search-words-in-any-order-regexp)
  (:when-loaded
    (company-tng-configure-default)
    (global-company-mode 1)

    (defun +company-return-default-or-complete ()
      (interactive)
      ;; number if selected, nil if not
      (if company-selection
          (company-complete-selection)
        (company-abort)
        (execute-kbd-macro (kbd "<return>"))))
    (define-key company-tng-map (kbd "<return>") #'+company-return-default-or-complete)

    ;; -- org-mode-specific backends --

    (add-hook 'prog-mode-hook
              (lambda ()
                (setq-local company-backends
                            '((company-yasnippet :with company-capf)
                              company-dabbrev-code
                              company-files))
                (setq-local company-transformers '(company-sort-by-backend-importance))))
    (eval-after-load 'org
      '(add-hook 'org-mode-hook
                 (lambda ()
                   (setq-local company-backends
                               '((company-dabbrev :with company-files))))))
    (eval-after-load 'latex
      '(add-hook 'LaTeX-mode-hook
                 (lambda ()
                   (setq-local company-backends'nil))))

    ;; - separator for orderless completion --

    (defvar +company-separator "&")
    (defun +company-insert-separator ()
      "Insert `+company-separator' during company completion."
      (interactive)
      (when (company-manual-begin)
        (insert +company-separator)))
    (define-key company-active-map (kbd "M-SPC") #'+company-insert-separator)
    (setq orderless-component-separator "[ &]")))

;; describe current selection
(-setup company-quickhelp
  (:load-after company)
  (:global "C-c l h c" company-quickhelp-mode)
  (:option company-quickhelp-delay 1)
  (:when-loaded
    (company-quickhelp-mode 1)))

;;;; templates:

;;;;; Tempel:

(-setup tempel-collection
  :disabled
  (:load-after tempel))

(-setup tempel
  (:global "M-*" #'tempel-insert)
  (:with-map tempel-map
    (:bind "M-<return>" #'tempel-next
           "C-o"        #'tempel-next)))

;; -- eglot integration --
;; (-setup eglot-tempel
;;   (eglot-tempel-mode t))

;;;;; Yasnippet

;; TODO: [[https://stackoverflow.com/questions/72601990/how-to-show-suggestions-for-yasnippets-when-using-eglot][on yasnippet x eglot integration]]

(-setup yasnippet-snippets)

(-setup yasnippet

  (:require-self)
  (:diminish yas-minor-mode)

  (:with-map yas-keymap
    (:bind "RET" yas-next-field-or-maybe-expand))

  (:when-loaded
    ;; load snippets
    (:also-load yasnippet-snippets)
    ;; add custom snippets dir
    (add-to-list 'yas-snippet-dirs
                 (expand-file-name "yasnippet/snippets"
                                   emacs/resources-dir))
    ;; reload all
    (with-eval-after-load 'yasnippet-snippets
      (yas-reload-all))))

;; -- yasnippet integration --

;; may cause freezing?
;; using cape, lsp + yasnippet capf

(-setup yasnippet-capf
  (:load-after yasnippet))

;;;; Cape

;; Completion at Point Extensions
;; https://github.com/minad/cape
;;
;; TODO: tweak, verify it works

(-setup cape
  (:require-self)
  (:also-load tempel tempel-collection)

  (:global "M-+" #'cape-prefix-map)

  ;; prevent lsp-mode from hanging
  ;; https://github.com/emacs-lsp/lsp-mode/issues/3555#issuecomment-2830321073
  (with-eval-after-load 'lsp-mode
    (advice-add #'lsp-completion-at-point :around #'cape-wrap-noninterruptible))

  ;; manual template expansion ---

  (defun ri/template-expand ()
    (interactive)
    (cond
     ((not (null (tempel-expand)))
      (progn
        (message "Tempel snippet...")
        (call-interactively #'tempel-expand)))
     ((not (null (yas--templates-for-key-at-point)))
      (progn
        (message "Yasnippet snippet...")
        (call-interactively #'yas-expand)))
     (t
      (message "No snippets here"))))

  (:global "M-/" #'ri/template-expand
           "C-M-/" #'hippie-expand)

  ;; helper var ---

  ;; helper functions
  (defun ri/capf-prepend-local (capfs)
    "Prepend buffer-local capfs with CAPFS."
    (setq-local completion-at-point-functions
                (append capfs completion-at-point-functions)))

  (defun ri/capf-override-local (capfs)
    "Override buffer-local capfs with CAPFS."
    (setq-local completion-at-point-functions
                (append capfs '(t))))

  (defvar ri/capf-local-default nil
    "The buffer-local original value of the capf variable.")

  (cl-defmacro ri/capf-create-mode-setup
      (&key hook
            (func #'ri/capf-override-local)
            capfs
            after-load)
    (cl-check-type hook symbol)
    (cl-check-type func symbol)
    (cl-check-type capfs list)
    (let ((body
           `(progn
              ,(let ((new-defun-name
                      (intern
                       (format "ri/capf-%s-setup"
                               (symbol-name hook)))))
                 `(add-hook ',hook
                            (defun ,new-defun-name ()
                              (when debug-on-error
                                (message "Debug: running: %S" ',new-defun-name)
                                (message "Debug: capf before: %S" completion-at-point-functions))
                              (,func ,capfs)
                              (when debug-on-error
                                (message "Debug: capf after: %S" completion-at-point-functions))))))))
      (if after-load
          `(with-eval-after-load ',after-load
             ,body)
        body)))

  ;; tweaks ---

  (defun ri/capf-prefix-length-2-advice (orig-fun &rest args)
    (cape-wrap-prefix-length orig-fun 2))

  (defun ri/capf-prefix-length-5-advice (orig-fun &rest args)
    (cape-wrap-prefix-length orig-fun 5))

  (advice-add 'tempel-complete :around #'ri/capf-prefix-length-2-advice)
  (advice-add 'cape-keyword    :around #'ri/capf-prefix-length-2-advice)

  (advice-add 'cape-dabbrev    :around #'ri/capf-prefix-length-5-advice)

  ;; defining ---

  ;; global defaults (fallback always)
  (setq-default completion-at-point-functions
                (list #'cape-file
                      #'cape-dabbrev
                      ;; #'cape-history ;; annoying minibuffer history?
                      ))

  ;; derived-modes default (specific major-modes usually override)

  (dolist (hook '(prog-mode-hook conf-mode-hook text-mode-hook))
    (add-hook
     hook
     (defun ri/capf-derived-mode-setup ()
       (interactive)
       (if (eq major-mode 'java-ts-mode)
           (when debug-on-error
             (message "Debug: major-mode %s excluded from derived mode setup"
                      major-mode))
         (when (local-variable-p 'completion-at-point-functions)
           (setq-local ri/capf-local-default
                       (remove 't completion-at-point-functions))
           (when debug-on-error
             (message "Debug: capf local default: %S" ri/capf-local-default)
             (message "Debug: capf now: %S" completion-at-point-functions)))
         (ri/capf-prepend-local
          (list (cape-capf-super #'yasnippet-capf
                 #'tempel-expand
                 #'cape-keyword)))
         (when debug-on-error
           (message "Debug: after prepending local: %s" ri/capf-local-default))))))

  ;; specific major-modes

  ;; elisp
  (ri/capf-create-mode-setup
   :hook emacs-lisp-mode-hook
   :capfs
   (list (cape-capf-super #'tempel-complete ;; #'yasnippet-capf
                          #'cape-keyword
                          #'elisp-completion-at-point)))

  ;; eshell
  (ri/capf-create-mode-setup
   :hook eshell-mode-hook
   :capfs
   (list (cape-capf-super #'tempel-complete ;; #'yasnippet-capf
                          #'cape-keyword
                          #'pcomplete-completions-at-point)))

  ;; lsp-mode
  (ri/capf-create-mode-setup
   :hook lsp-managed-mode-hook
   :after-load lsp-mode
   :capfs
   (list (cape-capf-super #'tempel-complete ;; #'yasnippet-capf
                          (cape-capf-buster
                           #'lsp-completion-at-point))))

  ;; org
  (ri/capf-create-mode-setup
   :hook org-mode-hook
   :after-load org
   :capfs
   (list (cape-capf-super #'tempel-complete ;; #'yasnippet-capf
                          #'cape-elisp-block
                          #'pcomplete-completions-at-point)
         #'cape-tex
         #'cape-rfc1345
         #'cape-emoji))

  ;; eglot-java-mode
  (ri/capf-create-mode-setup
   :hook eglot-java-mode-hook
   :after-load eglot-java
   :capfs
   (list (cape-capf-super
          #'tempel-complete ;; prefix len: 2
          (cape-capf-prefix-length #'eglot-completion-at-point 2))))
  )


;;;; Hippie-expand

;; A better dabbrev-expand.


(setup hippie-exp
  ;; replace dabbrev-expand with hippie-expand
  (global-set-key [remap dabbrev-expand] 'hippie-expand)

  ;; yasnippet integration
  (:with-feature yasnippet
    (:when-loaded
      (add-to-list 'hippie-expand-try-functions-list
                   #'yas-hippie-try-expand)))

  ;; tempel integration
  (:with-feature tempel
    (:when-loaded
      (add-to-list 'hippie-expand-try-functions-list
                   #'tempel-expand))))


;;;; Isearch (TODO: move)

;; - TODO: replace with hydra, so can use C-M-r for recursive edit.


(setup isearch
  (:when-loaded
    (:global "C-M-s" isearch-forward
             "C-M-r" isearch-backward)))



(provide 'mod-old-completion)
;;; mod-old-completion.el ends here
