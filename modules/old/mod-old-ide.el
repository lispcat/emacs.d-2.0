;;; mod-old-ide.el --- IDE and code                      -*- lexical-binding: t; -*-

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

;;;; toggle: lsp-mode vs eglot

;; To ease switching between eglot and lsp-mode, i made a variable.

(defcustom ri/lsp-backend 'lsp-mode
  "Which LSP backend to use."
  :type '(choice
          (const :tag "Eglot" eglot)
          (const :tag "lsp-mode" lsp-mode))
  :group 'my-config)

(defun ri/lsp-p ()
  (pcase ri/lsp-backend
    ('lsp-mode t)
    ('eglot nil)
    (_ (warn "Invalid value for ri/lsp-backend: %s"
             ri/lsp-backend))))

(defun ri/eglot-p ()
  (pcase ri/lsp-backend
    ('lsp-mode nil)
    ('eglot t)
    (_ (warn "Invalid value for ri/lsp-backend: %s"
             ri/lsp-backend))))

;; unit test
(unless
    (and (let ((ri/lsp-backend 'lsp-mode))
           (and (ri/lsp-p)
                (not (ri/eglot-p))))
         (let ((ri/lsp-backend 'eglot))
           (and (ri/eglot-p)
                (not (ri/lsp-p)))))
  (error "Unit test for ri/lsp-backend failed."))



;;;; sane defs


;; newfile templates
(auto-insert-mode)

;; diminish auto-fill-mode
;; (auto-fill-mode auto-breaks line if too long)
(diminish 'auto-fill-mode)

;; spaces > tabs
(setq-default indent-tabs-mode nil)

;; auto-scroll compilation buffer
(setc compilation-scroll-output t)

;; buttonize urls
(add-hook 'after-init-hook #'global-goto-address-mode)


;;;; parenthesis matching


(setup elec-pair
  (:require-self)

  ;; disable "<" pair expansion
  (defun ri/disable-<-pair-expansion ()
    (setq-local electric-pair-inhibit-predicate
                `(lambda (c)
                   (if (char-equal c ?<)
                       t
                     (,electric-pair-inhibit-predicate c)))))
  (add-hook 'org-mode-hook #'ri/disable-<-pair-expansion)

  ;; enable
  (electric-pair-mode 1))


;;;; tooling

;;;;; direnv


(-setup direnv
  (direnv-mode 1))

;; lorri (extension to direnv)
(defun ri/lorri-init ()
  "Run `lorri init` in the current directory and show the output."
  (interactive)
  (when (y-or-n-p "Run `lorri init`? ")
    (shell-command "lorri init")))


;;;;; hex colors

;; Colorize hex colors.


(-setup rainbow-mode
  (:diminish)
  (:hook-into prog-mode-hook))


;;;;; colorize ANSI escape sequences


(with-eval-after-load 'ansi-color
  (add-hook 'compilation-filter-hook 'ansi-color-compilation-filter))


;;;; project management

;;;;; projectile

;; Works best with lsp-mode.

;; TODO: possible to use only project.el, since projectile broken over tramp?
(-setup projectile
  (:only-if (ri/lsp-p))

  (projectile-mode +1)
  (:global "C-c p" 'projectile-command-map)
  (:option projectile-compile-use-comint-mode t)
  (:with-map projectile-command-map
    (:bind "c L" #'ri/lorri-init)
    (with-eval-after-load 'consult
      (:bind "s r" #'consult-ripgrep)))
  (:when-loaded
    ;; Hack: fix poor performance on TRAMP
    (advice-add 'projectile-project-root :before-while
                (lambda (&optional dir)
                  (not (file-remote-p (or dir default-directory)))))))

;; all-in-one buffers, files, projects (depends on consult)
(-setup consult-projectile
  (:load-after projectile)
  (:with-map projectile-command-map
    (:bind "TAB" #'consult-projectile)))


;;;;; project

;; Works best with eglot.


(setup project
  (:only-if (ri/eglot-p))

  (defun project-compile-interactive ()
    "Interactively compile with comint."
    (declare (interactive-only compile))
    (interactive)
    (let ((current-prefix-arg '(4)))
      (call-interactively #'project-compile)))
  (:option xref-search-program 'ripgrep)
  (:when-loaded
    (global-set-key (kbd "C-c p") project-prefix-map))
  (:with-map project-prefix-map
    (:bind "C" project-compile-interactive
           "s" consult-ripgrep
           "S" project-shell
           "b" consult-project-buffer)))

;; Note: obsolete, consult-project-buffer is the same?
;; (-setup consult-project-extra
;;   (:load-after consult)
;;   (:require-self)
;;   (:with-map project-prefix-map
;;     (:bind "F" consult-project-extra-find)))


;;;; syntax checkers

;;;;; Flycheck


(-setup flycheck
  (:only-if (ri/lsp-p))

  (:option flycheck-idle-change-delay 0.4
           flycheck-display-errors-delay 0.8)
  (add-hook 'after-init-hook #'global-flycheck-mode)

  (:when-loaded
    (-setup flycheck-inline
      (add-hook 'flycheck-mode-hook #'flycheck-inline-mode))))


;;;;; Flymake

;; The built-in syntax checker. Integrates well with Eglot, but not with lsp-mode.


(setup flymake
  (:only-if (ri/eglot-p))

  (:option flymake-no-changes-timeout 0.3
           flymake-wrap-around nil
           ;; flymake-show-diagnostics-at-end-of-line t
           ;; flymake-show-diagnostics-at-end-of-line 'fancy
           ;; flymake-show-diagnostics-at-end-of-line 'short
           flymake-show-diagnostics-at-end-of-line nil
           )
  ;; TODO: create hydra for jumping next/prev/diagnostics
  (:with-map flymake-mode-map
    (:bind "C-c ! n" flymake-goto-next-error
           "C-c ! p" flymake-goto-prev-error
           "C-c ! l" flymake-show-diagnostics-buffer)))


;;;; LSP client

;;;;; optimizations

;;;;;; Lsp-booster

;; https://github.com/blahgeek/emacs-lsp-booster


(setup emacs
  (:only-if (ri/lsp-p))

  (defun lsp-booster--advice-json-parse (old-fn &rest args)
    "Try to parse bytecode instead of json."
    (or
     (when (equal (following-char) ?#)
       (let ((bytecode (read (current-buffer))))
         (when (byte-code-function-p bytecode)
           (funcall bytecode))))
     (apply old-fn args)))
  (advice-add (if (progn (require 'json)
                         (fboundp 'json-parse-buffer))
                  'json-parse-buffer
                'json-read)
              :around
              #'lsp-booster--advice-json-parse)

  (defun lsp-booster--advice-final-command (old-fn cmd &optional test?)
    "Prepend emacs-lsp-booster command to lsp CMD."
    (let ((orig-result (funcall old-fn cmd test?)))
      (if (and (not test?)                             ;; for check lsp-server-present?
               (not (file-remote-p default-directory)) ;; see lsp-resolve-final-command, it would add extra shell wrapper
               lsp-use-plists
               (not (functionp 'json-rpc-connection))  ;; native json-rpc
               (executable-find "emacs-lsp-booster"))
          (progn
            (when-let ((command-from-exec-path (executable-find (car orig-result))))  ;; resolve command from exec-path (in case not found in $PATH)
              (setcar orig-result command-from-exec-path))
            (message "Using emacs-lsp-booster for %s!" orig-result)
            (cons "emacs-lsp-booster" orig-result))
        orig-result)))
  (advice-add 'lsp-resolve-final-command :around #'lsp-booster--advice-final-command))


;;;;;; eglot-booster

;; Vastly improve the performance of eglot.
;; https://github.com/jdtsmith/eglot-booster


;; Note: try experimenting performance difference by running
;; M-x eglot-booster.
(-setup (eglot-booster :host github :repo "jdtsmith/eglot-booster")
  (:only-if (ri/eglot-p))
  
  (:load-after elgot)
  (:when-loaded
    (eglot-booster-mode)))


;;;;; Lsp-mode


(-setup lsp-mode
  (:only-if (ri/lsp-p))
  (:option lsp-keymap-prefix "C-c l"     ; keymap
           lsp-completion-provider :none ; supply own capf with cape
           lsp-idle-delay 0.5            ; refresh rate
           ;; If lag, don't update inlay hints on scroll
           ;; ([[https://github.com/emacs-lsp/lsp-mode/issues/4113]])
           ;; lsp-update-inlay-hints-on-scroll nil
           )
  (add-hook 'lsp-mode-hook #'lsp-enable-which-key-integration))

(-setup lsp-ui
  (:only-if (ri/lsp-p))
  (:load-after lsp-mode)
  ;; -- misc --
  (:option lsp-eldoc-enable-hover nil)
  ;; -- Sideline --
  (:option lsp-ui-sideline-delay 0.2              ; sideline delay
           lsp-ui-sideline-show-hover nil         ; show hover mesgs
           lsp-ui-sideline-show-code-actions nil) ; show code actions
  ;; -- Peek --
  (:option lsp-ui-peek-always-show nil) ; show ui even if one result
  (:with-map lsp-ui-mode-map
    (:bind [remap xref-find-definitions] lsp-ui-peek-find-definitions
           [remap xref-find-references] lsp-ui-peek-find-references))
  ;; -- Doc --
  (:option lsp-ui-doc-position 'top      ; location of popup
           lsp-ui-doc-delay 0.5          ; popup delay
           lsp-ui-doc-alignment 'frame   ; where to align to(?)
           lsp-ui-doc-show-with-cursor t ; show doc of thing at point
           lsp-ui-doc-show-with-mouse t) ; show doc of thing at mouse
  (:with-map lsp-ui-doc-frame-mode-map
    (:bind "q" lsp-ui-doc-hide
           "u" lsp-ui-doc-unfocus-frame))
  ;; -- imenu --
  (:option lsp-ui-imenu-kind-position 'top      ; vert. alignment
           lsp-ui-imenu-auto-refresh-delay 1.0) ; refresh delay
  ;; misc
  (with-eval-after-load 'lsp-mode
    (:with-map lsp-command-map
      (:bind "v i" #'lsp-ui-imenu))))


;;;;; Eglot


(setup eglot
  (:only-if (ri/eglot-p))
  :disabled

  (:option eglot-report-progress nil)
  (:with-map eglot-mode-map
    (:bind "C-c l a" eglot-code-actions
           "C-c l A" eglot-code-action-quickfix ;; what's this do?
           "C-c l r" eglot-rename
           "C-c l h" eldoc
           "C-c l f" eglot-format
           "C-c l F" eglot-format-buffer
           "C-c l R" eglot-reconnect
           "C-c l n" flycheck-next-error
           "C-c l p" flycheck-previous-error
           "C-c l ?" xref-find-references
           "C-c l ]" xref-go-forward
           "C-c l [" xref-go-back)))

;; -- eglot-x --

;; Eglot does not support extensions to the LSP protocol. This package adds them.
;; https://github.com/nemethf/eglot-x
;;
;; Useful looking functions:
;; - ! eglot-x-expand-macro
;; - ! eglot-x-reload-workspace
;; - ! eglot-x-analyzer-status
;; - ? eglot-x-ask-related-tests
;; - eglot-x-rebuild-proc-macros
;; - eglot-x-run-flycheck
;; - eglot-x-view-recursive-memory-layout

(-setup (eglot-x :host github :repo "nemethf/eglot-x")
  (:only-if (ri/eglot-p))

  (:load-after eglot)
  (:when-loaded
    (eglot-x-setup)
    (:with-map eglot-mode-map
      (:bind "C-c l q s" eglot-x-analyzer-status
             "C-c l q R" eglot-x-reload-workspace
             "C-c l q e" eglot-x-expand-macro
             "C-c l q p" eglot-x-rebuild-proc-macros))))

;; -- consult-eglot --

;; An all-in-one consult command to view everything.
;; ((c . "Class") (f . "Function") (e . "Enum") (i . "Interface")
;;  (m . "Module") (n . "Namespace") (p . "Package")
;;  (s . "Struct") (t . "Type Parameter") (v . "Variable")
;;  (A . "Array") (B . "Boolean") (C . "Constant")
;;  (E . "Enum Member") (F . "Field") (M . "Method") (N . "Number")
;;  (O . "Object") (P . "Property") (S . "String") (o . "Other"))

(-setup consult-eglot
  (:only-if (ri/eglot-p))

  (:load-after consult eglot)
  (:when-loaded
    (:with-map eglot-mode-map
      (:bind "C-c l s" consult-eglot-symbols))))

;; -- eldoc --

;; show documentation at point
(setup eldoc
  (:only-if (ri/eglot-p))

  (:diminish)
  (:option eldoc-echo-area-prefer-doc-buffer t))

;; Pop-up documentation frame for thing at point.
;; https://github.com/casouri/eldoc-box
(-setup eldoc-box
  (:only-if (ri/eglot-p))

  (:load-after eglot)
  (:diminish eldoc-box-hover-mode)
  (:option eldoc-box-offset '(16 16 48))
  (add-hook 'eglot-managed-mode-hook #'eldoc-box-hover-mode t))

;;;; Langs

;; - Lisp
;;   - all
;;   - Elisp
;;   - Scheme
;; - Nix
;; - Rust
;; - Lua
;; - C
;; - Java
;; - Haskell
;; - Yaml
;; - HTML
;; - Typst
;; - Markdown

;;;;; Lisp

;;;;;; for all


(defvar ri/lisp-mode-hooks
  '(emacs-lisp-mode-hook
    lisp-data-mode-hook
    scheme-mode-hook
    clojure-mode-hook))

;; Colorize matching parens
(-setup rainbow-delimiters
  (:hook-into-all ri/lisp-mode-hooks))

;; Structural editing (advanced)
(-setup paredit
  (:diminish)
  (:hook-into-all ri/lisp-mode-hooks)
  (:with-map paredit-mode-map
    (:bind "M-r" nil)))


;;;;;; Elisp


(setup emacs-lisp-mode
  (:hook (defun ri/emacs-lisp-mode-setup ()
           (auto-fill-mode 1)
           (setq-local fill-column 80)))
  (:bind "C-c C-n" outline-next-visible-heading
         "C-c C-p" outline-previous-visible-heading)

  ;; flycheck tweak
  (with-eval-after-load 'flycheck
    (setq-default flycheck-disabled-checkers '(emacs-lisp-checkdoc emacs-lisp)))

  ;; support org-style links
  (-setup orglink
    (:hook-into emacs-lisp-mode-hook))

  ;; hide license header
  (setup elide
    (:with-hook emacs-lisp-mode-hook
      (:hook #'elide-head-mode))))


;;;;;; Scheme (disabled)

;; Scheme is a family of Lisp languages, which includes Guile Scheme, a Lisp used for configuring GNU Guix (previous distro).


;; improved scheme editing
(-setup geiser
  :disabled

  (:match-file "\\.scm\\'")
  (:option geiser-default-implementation 'guile
           geiser-active-implementations '(guile)
           geiser-implementations-alist  '(((regexp "\\.scm$") guile))))

;; improved guile (dialect of scheme) editing
(-setup geiser-guile
  :disabled

  (:load-after geiser))


;;;;;; Clojure

;; https://github.com/clojure-emacs/clojure-mode


(-setup clojure-mode
  (:option clojure-align-forms-automatically t)
  (:when-loaded
    (add-hook 'clojure-mode-hook #'subword-mode)))

;; (-setup clojure-lsp
;;   (:only-if (ri/lsp-p))
;;   (:load-after lsp-mode)
;;   (:when-loaded
;;     (add-hook 'clojure-mode-hook #'lsp)
;;     (add-hook 'clojurec-mode-hook #'lsp)
;;     (add-hook 'clojurescript-mode-hook #'lsp))
;;   )


;;;;; Nix


(-setup nix-mode
  (pcase ri/lsp-backend
    ('lsp-mode
     (:hook lsp-deferred))
    ('eglot
     (:hook eglot-ensure))))


;;;;; Lua


(-setup lua-mode
  (:when-loaded
    (with-eval-after-load 'lsp-lua
      ;; fix issue with externally installed server
      (setq lsp-clients-lua-language-server-command
            "lua-language-server")
      ;; renoise lua api definitions
      ;; (setq lsp-lua-workspace-library "'Lua.workspace.library': {'/home/sui/Music/prod/scripts/renoise-lua/definitions': true}")
      (setq lsp-lua-workspace-library (ht ("/home/sui/Music/prod/scripts/renoise-lua/definitions" t)))
      (setq lsp-lua-runtime-plugin "/home/sui/Music/prod/scripts/renoise-lua/definitions/plugin.lua")
      )

    ;; fix pt.2
    ;; (defun ri/lsp-clients-lua-language-server-test ()
    ;;   "(Improved) Test Lua language server binaries and files."
    ;;   (or (and (f-exists? lsp-clients-lua-language-server-main-location)
    ;;            (f-exists? lsp-clients-lua-language-server-bin))
    ;;       (f-exists? (car (split-string lsp-clients-lua-language-server-command)))))

    ;; (advice-add #'lsp-clients-lua-language-server-test
    ;;             :override
    ;;             #'ri/lsp-clients-lua-language-server-test)
    ))


;;;;; Rust


(-setup rust-mode
  (:option rust-mode-treesitter-derive t
           rust-rustfmt-switches '("--edition" "2021")))

(-setup rustic
  (:load-after rust-mode)
  (:option rustic-format-on-save t
           rustic-rustfmt-args "--edition 2021"
           rustic-cargo-use-last-stored-arguments t)

  (:with-map rustic-mode-map
    (:bind "C-c C-c M-r" rustic-cargo-comint-run
           "C-c C-c l" flycheck-list-errors
           "C-c C-c A" rustic-cargo-add
           "C-c C-c R" rustic-cargo-rm
           "C-c C-c a" lsp-execute-code-action
           "C-c C-c r" lsp-rename
           "C-c C-c q" lsp-workspace-restart
           "C-c C-c Q" lsp-workspace-shutdown
           "C-c C-c s" lsp-rust-analyzer-status
           "C-c C-c h" lsp-describe-thing-at-point))

  ;; -- Playground --

  (-setup rust-playground
    (:require-self))

  ;; -- Company Integration --

  (with-eval-after-load 'company
    (add-hook 'rust-ts-mode-hook
              (lambda ()
                (setq-local company-idle-delay 0.3
                            company-minimum-prefix-length 2))))

  ;; -- Lsp-mode Integration --

  (setup emacs
    (:only-if (ri/lsp-p))
    (:load-after lsp-mode)
    (:option
     ;; linter
     lsp-rust-analyzer-cargo-watch-command "clippy"
     ;; Show func args names
     lsp-rust-analyzer-display-parameter-hints t
     ;; Show hidden reborrows (e.g. &*(&*jargon))
     lsp-rust-analyzer-display-reborrow-hints "never"
     ;; Show hidden lifetimes
     lsp-rust-analyzer-display-lifetime-elision-hints-enable "skip_trivial"
     ;; Show hidden lifelimes, show param names, not index
     lsp-rust-analyzer-display-lifetime-elision-hints-use-parameter-names nil
     ;; Show closure return type
     lsp-rust-analyzer-display-closure-return-type-hints t
     ;; Show hints for method chains
     lsp-rust-analyzer-display-chaining-hints t)
    (defun ri/rust-lsp-hook ()
      (setq-local
       lsp-lens-enable nil
       lsp-idle-delay 0.5             ; ?
       ;; Sideline
       lsp-ui-sideline-delay 0.3
       ;; Doc
       lsp-eldoc-render-all t         ; too much?
       lsp-ui-doc-max-height 13))
    (add-hook 'lsp-mode-hook #'ri/rust-lsp-hook))

  ;; -- Eglot Integration --

  (setup emacs
    (:only-if (ri/eglot-p))
    (:load-after eglot)
    (:option rustic-lsp-client 'eglot)))


;;;;;; Rustowl (disabled)

;; Note that this doesn't work with Eglot: https://github.com/cordx56/rustowl/issues/16


;; (-setup (rustowl :host github :repo "lispcat/rustowl-fork")
;;   (:load-after eglot rust-mode)
;;   (:when-loaded
;;     ;; (add-to-list 'eglot-server-programs
;;     ;;              '((rust-mode rust-ts-mode rustic-mode) . ("rustowl")))
;;     ))


;;;;; Java


(-setup lsp-java
  (:only-if (ri/lsp-p))
  (:load-after lsp-mode)

  (:option lsp-java-format-settings-profile "GoogleStyle"
           lsp-java-format-settings-url (expand-file-name
                                         "java/eclipse-java-google-style.xml"
                                         emacs/resources-dir))
  (:with-feature java-mode
    (:when-loaded
      (:hook lsp-deferred)
      (:hook auto-fill-mode)
      (:local-set fill-column 100)
      (:bind "<f9>" #'projectile-compile-project)))

  (:with-feature java-ts-mode
    (:when-loaded
      (:hook lsp-deferred)
      (:hook auto-fill-mode)
      (:local-set fill-column 100)
      (:bind "<f9>" #'projectile-compile-project))))


(-setup eglot-java
  (:only-if (ri/eglot-p))
  (:load-after eglot)

  (:hook-into java-mode-hook
              java-ts-mode-hook)
  (:with-map eglot-java-mode-map
    (:bind "C-c l l n" eglot-java-file-new
           "C-c l l x" eglot-java-run-main
           "C-c l l t" eglot-java-run-test
           "C-c l l N" eglot-java-project-new
           "C-c l l T" eglot-java-project-build-task
           "C-c l l R" eglot-java-project-build-refresh))
  (:when-loaded
    (setq eglot-java-user-init-opts-fn 'custom-eglot-java-init-opts)
    (defun custom-eglot-java-init-opts (server eglot-java-eclipse-jdt)
      "Custom options that will be merged with any default settings."
      `(:settings
        (:java
         (:format
          (:settings
           (:url ,(concat "file://"
                          (expand-file-name "java/eclipse-java-google-style.xml"
                                            emacs/resources-dir)))
           :enabled t)))))
    (add-hook 'eglot-managed-mode-hook
              (defun eglot-connect-hook-cape-capf-fix ()
                (when debug-on-error
                  (message "Debug: running eglot-connect-hook-cape-capf-fix"))
                (when (eq (nth 0 completion-at-point-functions)
                          'eglot-completion-at-point)
                  (pop completion-at-point-functions)))))
  (add-to-list 'ri/eglot-override-syntax-checker '(java-ts-mode flymake))
  (add-to-list 'ri/eglot-override-syntax-checker '(java-mode flymake))

  (defun ri/java-mode-setup (mode)
    (add-hook mode #'eglot-ensure)
    (add-hook mode #'auto-fill-mode)
    (setq-local fill-column 100)
    (define-key (symbol-value (intern (format "%s-map" mode)))
                (kbd "<f9>") #'projectile-compile-project))

  (with-eval-after-load 'java-mode
    (ri/java-mode-setup 'java-mode))
  (with-eval-after-load 'java-ts-mode
    (ri/java-mode-setup 'java-ts-mode)))

;;;;; Typescript

;; (elpaca-wait)

(with-eval-after-load 'treesit
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode)))

;; (elpaca-wait)

;;;;; C


(setup cc-mode
  (:when-loaded
    (add-to-list 'c-default-style '(c-mode . "cc-mode"))
    (define-key c-mode-map (kbd "<f8>")
                (pcase ri/lsp-backend
                  ('lsp-mode #'projectile-compile-project)
                  ('eglot    #'project-compile-interactive))))
  (:with-hook c-mode-hook
    (when (ri/lsp-p)
      (:hook lsp-deferred)
      (:hook (defun ri/c-mode-hook ()
               (setq-local lsp-idle-delay 0.1
                           lsp-enable-indentation nil
                           lsp-enable-on-type-formatting nil)
               (c-set-offset 'case-label '+))))
    (when (ri/eglot-p)
      (:hook eglot-ensure))))


;;;;; Haskell


(-setup haskell-mode
  (:match-file ".hs")
  (:with-feature haskell-cabal
    (:match-file ".cabal")))


;;;;; Scala (disabled)


(-setup scala-mode
  :disabled)


;;;;; YAML


(-setup yaml-mode)


;;;;; HTML


(setup sgml-mode
  (:when-loaded
    (:with-map html-mode-map
      ;; remove an intrusive keybind
      (:bind "M-o" nil))))


;;;;; Markdown


(-setup markdown-mode
  (:match-file "\\.md\\'")
  (:with-mode gfm-mode
    (:match-file "README\\.md\\'" ))

  (:option markdown-fontify-code-blocks-natively t)
  (:when-loaded
    (add-hook 'markdown-mode-hook
              (defun ri/setup-markdown-mode ()
                ;; (visual-fill-column-mode 1)
                (display-line-numbers-mode 0)))))


;;;;; Typst


(-setup (typst-ts-mode :type git :host codeberg :repo "meow_king/typst-ts-mode")
  (:option typst-ts-mode-grammar-location
           (expand-file-name
            "tree-sitter/libtree-sitter-typst.so"
            user-emacs-directory))

  ;; open output pdf in other window
  (defun ri/typst-ts-mode-open-pdf ()
    (interactive)
    (let* ((orig-win (selected-window))
           (target-extension "pdf")
           (current-path (buffer-file-name))
           (target-path (file-name-with-extension current-path
                                                  target-extension)))
      (find-file-other-window target-path)
      (select-window orig-win)))
  ;; (add-hook 'typst-ts-mode-hook #'ri/typst-ts-mode-open-pdf)
  (:option typst-ts-preview-function #'ri/typst-ts-mode-open-pdf)

  ;; auto compile
  ;; (add-hook 'typst-ts-mode-hook #'typst-ts-watch-mode)
  )


;;;;; Kerolox (disabled)


(-setup emacs
  :disabled

  ;; Major-mode for .rp1 files
  (define-derived-mode kerolox-mode prog-mode "kerolox"
    "Major mode for editing kerolox (.rp1) files."
    :group 'kerolox)

  (with-eval-after-load 'lsp-mode
    ;; Register LSP server and setup LSP server
    (add-to-list 'lsp-language-id-configuration '(kerolox-mode . "kerolox"))
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection '("/home/sui/Code/cloned/saturn-v/target/release/saturn-v" "lsp"))
      :major-modes '(kerolox-mode)
      :server-id 'saturn-v-lsp)))

  ;; -- Kerolox treesit mode and LSP --

  (define-derived-mode kerolox-ts-mode kerolox-mode "kerolox[ts]"
    "Tree-sitter based major mode for editing kerolox (.rp1) files."
    :group 'kerolox

    (when (and (fboundp 'treesit-available-p)
               (treesit-available-p))

      ;; create parser for this buffer
      (treesit-parser-create 'kerolox)

      (setq-local treesit-font-lock-feature-list
                  '((comment)
                    (keyword string)
                    (constant type)
                    (function variable module constructor)
                    (operator punctuation)))

      (setq-local font-lock-defaults nil)

      ;; Set up face mapping for tree-sitter query capture names to Emacs faces
      (defvar kerolox-ts-font-lock-settings
        (treesit-font-lock-rules
         :language 'kerolox
         :feature 'comment
         '((comment) @font-lock-comment-face)

         :language 'kerolox
         :feature 'constant
         '((integer) @font-lock-constant-face
           (value (symbol)) @font-lock-constant-face)

         :language 'kerolox
         :feature 'variable
         '((variable) @font-lock-variable-name-face)

         :language 'kerolox
         :feature 'module
         '((import (symbol)) @font-lock-preprocessor-face)

         :language 'kerolox
         :feature 'type
         '((type (symbol)) @font-lock-type-face)

         :language 'kerolox
         :feature 'function
         '((definition relation: (symbol)) @font-lock-function-name-face
           (atom head: (symbol)) @font-lock-function-name-face)

         :language 'kerolox
         :feature 'constructor
         '((rule relation: (symbol)) @font-lock-function-name-face)

         :language 'kerolox
         :feature 'punctuation
         '(([":-" "," "."]) @font-lock-delimiter-face
           (["(" ")"]) @font-lock-bracket-face)

         :language 'kerolox
         :feature 'operator
         '((binary_expr op: (_)) @font-lock-builtin-face
           (unary_expr op: (_)) @font-lock-builtin-face
           (cardinality kind: (_)) @font-lock-builtin-face)

         :language 'kerolox
         :feature 'keyword
         '((["constrain" "decision" "define" "import" "output" "soft"]) @font-lock-keyword-face
           (constraint_kind) @font-lock-keyword-face))
        "Font-lock settings for Kerolox.")

      ;; Set font-lock settings from the defined rules
      (setq-local treesit-font-lock-settings kerolox-ts-font-lock-settings)

      (treesit-major-mode-setup)))

  ;; Register LSP server and setup LSP server
  (with-eval-after-load 'lsp-mode
    (add-to-list 'lsp-language-id-configuration '(kerolox-ts-mode . "kerolox"))
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection '("/home/sui/Code/cloned/saturn-v/target/release/saturn-v" "lsp"))
      :major-modes '(kerolox-ts-mode)
      :server-id 'saturn-v-ts-lsp)))

  ;; -- kerolox - tree-sitter generic --

  (with-eval-after-load 'treesit
    ;; Configure the language grammar source and mapping
    (when (and (fboundp 'treesit-available-p)
               (treesit-available-p))
      ;; Define grammar source
      (add-to-list 'treesit-language-source-alist
                   '(kerolox . ("https://github.com/marceline-cramer/saturn-v" nil "tree-sitter-kerolox/src")))

      ;; ;; Set up language mapping
      ;; (add-to-list 'treesit-language-remap-alist '(kerolox-ts-mode . kerolox))

      ;; Only install if not already installed
      ;; (unless (treesit-language-available-p 'kerolox)
      ;;   (treesit-install-language-grammar 'kerolox))
      (treesit-install-language-grammar 'kerolox)
      ))

  ;; Auto-start LSP when opening .rp1 files with tree-sitter mode
  (add-hook 'kerolox-ts-mode-hook #'lsp-deferred)

  ;; Kerolox misc

  ;; Remap regular mode to tree-sitter mode
  (setq major-mode-remap-alist
        '((kerolox-mode . kerolox-ts-mode)))

  ;; -- Kerolox - Auto-mode-alist --

  ;; Associate file name pattern with major-mode
  (add-to-list 'auto-mode-alist '("\\.rp1\\'" . kerolox-ts-mode)))


;;;; Meta

;;;;; Tree-sitter setup


(-setup treesit-auto
  (:option treesit-auto-install 'prompt)
  (:autoload global-treesit-auto-mode)
  (global-treesit-auto-mode))


;;;;; Outline indent

;; An extension to the built-in outline-mode (used in org-mode folding), to support code-folding by indent.
;; https://github.com/jamescherti/outline-indent.el

;; For config specific to outline-mode, check out [[*leader-o][leader-o]].

(-setup outline-indent
  (:diminish outline-minor-mode)
  (:diminish outline-indent-minor-mode)

  (:option outline-indent-ellipsis " ‣")

  (leader-bind
    "o <up>" '(outline-indent-move-subtree-up :wk "move-up")
    "o <down>" '(outline-indent-move-subtree-down :wk "move-down")
    "o <left>" '(outline-indent-shift-left :wk "move-left")
    "o <right>" '(outline-indent-shift-right :wk "move-right"))

  ;; Per Mode config:
  (:when-loaded
    ;; -- Global hook --
    (:with-hook outline-minor-mode-hook
      (:hook (lambda ()
               (setq-local make-window-start-visible t))))
    ;; -- Emacs Lisp mode --
    (:with-hook emacs-lisp-mode-hook
      (defvar ri/emacs-lisp-outline-regexp "^;;;+ .*" ; "^\\(;;;+ .*\\|(\\)" ; "^\\(;;;+\\) .*"
        "The regexp to match for Elisp header comments.")
      (:hook (lambda ()
               (outline-indent-minor-mode)
               (setq-local outline-regexp ri/emacs-lisp-outline-regexp
                           outline-level
                           (lambda ()
                             (if (looking-at ri/emacs-lisp-outline-regexp)
                                 (- (match-end 1) (match-beginning 1) 2)
                               0))))))))


;;;;;; archive

;;   ;; outline-cycle
;;   (defun ri/outline-toggle (&optional univ)
;;     "Toggle previous heading.

;; If hide, fold only current heading.
;; If show, open only current heading.

;; If ran with Universal Argument, run `ri/outline-cycle-buffer' instead."
;;     (interactive "P")
;;     ;; go to prev heading
;;     (outline-back-to-heading)
;;     ;; universal arg
;;     (if current-prefix-arg
;;         (ri/outline-cycle-buffer)
;;       ;; toggle
;;       (let ((action
;;              (if (outline-invisible-p (pos-eol))
;;                  'to-show
;;                'to-hide)))
;;         (pcase action
;;           ('to-hide
;;            (outline-hide-entry))
;;           ('to-show
;;            (outline-show-entry))
;;           (_ (error "bug"))))))

;;   (ri/defhydra-repeat ri/outline-toggle
;;                       (";" "<backtab>"))

;; (defun ri/outline-toggle-meta (&optional univ)
;;     "Toggle subtree at previous heading.

;; If hide, fold current and all subheadings, and show tree.
;; If show, open /everything/ under the heading.

;; If ran with Universal Argument, run `ri/outline-cycle-buffer' instead."
;;     (interactive "P")
;;     ;; go to prev heading
;;     (outline-back-to-heading)
;;     ;; universal arg
;;     (if current-prefix-arg
;;         (ri/outline-cycle-buffer)
;;       ;; toggle
;;       (let ((action
;;              (if (outline-invisible-p (pos-eol))
;;                  'to-show
;;                'to-hide)))
;;         (pcase action
;;           ('to-hide
;;            (outline-hide-subtree)
;;            (outline-show-branches))
;;           ('to-show
;;            (outline-show-subtree))
;;           (_ (error "bug"))))))

;;   (ri/defhydra-repeat ri/outline-toggle-meta
;;                       (";" "<backtab>"))

;;   ;; outline-cycle buffer
;;   (defun ri/outline-cycle-buffer (&optional level)
;;     (interactive (list (when current-prefix-arg
;;                          (prefix-numeric-value current-prefix-arg))))
;;     (let (top-level)
;;       (save-excursion
;;         (goto-char (point-min))
;;         (while (not (or (eq top-level 1) (eobp)))
;;           (when-let ((level (and (outline-on-heading-p t)
;;                                  (funcall outline-level))))
;;             (when (< level (or top-level most-positive-fixnum))
;;               (setq top-level (max level 1))))
;;           (outline-next-heading)))
;;       (cond
;;        (level
;;         (outline-hide-sublevels level)
;;         (setq outline--cycle-buffer-state 'all-heading)
;;         (message "All headings up to level %s" level))
;;        ((or (eq outline--cycle-buffer-state 'show-all)
;;             (eq outline--cycle-buffer-state 'top-level))
;;         (outline-show-all)
;;         (outline-hide-region-body (point-min) (point-max))
;;         (setq outline--cycle-buffer-state 'all-heading)
;;         (message "All headings"))
;;        (t
;;         (outline-show-all)
;;         (setq outline--cycle-buffer-state 'show-all)
;;         (message "Show all")))))

;;   (ri/defhydra-repeat ri/outline-cycle-buffer
;;                       (";" "<backtab>"))

;;   ;; special TAB, cycle if on heading
;;   (defun ri/indent-for-tab-command--outline-advice (orig-fn &rest args)
;;     "Advice for alternative TAB behavior if over outline heading."
;;     (if (and (eq major-mode 'emacs-lisp-mode)
;;              (save-excursion
;;                (beginning-of-line)
;;                (looking-at "^;;;+ .*$")))
;;         (ri/outline-toggle)
;;       (apply orig-fn args)))

;;   (advice-add 'indent-for-tab-command :around
;;               #'ri/indent-for-tab-command--outline-advice)

;; run outline-hide-body only after first focus (add to .dir-locals.el)
;; (defun ri/hide-outline-on-open (func &rest args)
;;   "Hide outlines when opening files via dired or projectile."
;;   (let ((result (apply func args)))
;;     ;; After the file is opened, hide outlines if conditions are met
;;     (when (and (buffer-file-name)
;;                outline-indent-minor-mode)
;;       (outline-hide-body))
;;     result))

;; (advice-add 'find-file :around #'ri/hide-outline-on-open)
;; (advice-add 'dired-find-file :around #'ri/hide-outline-on-open)
;; (advice-add 'projectile-find-file :around #'ri/hide-outline-on-open)
;; (advice-add 'projectile-find-file-dwim :around #'ri/hide-outline-on-open)

;; (:with-map outline-minor-mode-map
;;   (:bind "<backtab>" ri/outline-toggle-meta))

;; (:when-loaded
;;   (defun ri/outline-faces-setup ()
;;     (dolist (face-config
;;              '((outline-1 1.9 nil)
;;                (outline-2 1.6 nil)
;;                (outline-3 1.3 t)
;;                (outline-4 1.1 t)
;;                (outline-5 1.0 t)
;;                (outline-6 1.0 t)
;;                (outline-7 1.0 t)
;;                (outline-8 1.0 t)))
;;       (let ((face (nth 0 face-config))
;;             (height (nth 1 face-config))
;;             (over (nth 2 face-config)))
;;         (set-face-attribute face nil :height height :overline over)))
;;     ;; extras
;;     (with-eval-after-load 'org
;;       (set-face-attribute 'org-ellipsis nil :foreground 'unspecified)))
;;   ;; run now
;;   (ri/outline-faces-setup)
;;   ;; run after each theme load
;;   (add-hook 'ri/after-enable-theme-hook #'ri/outline-faces-setup)

;;   )



;;;;;; Outline faces (disabled for now for testing)

;; - outline-minor-faces : Highlight section headings.
;; - backline : Make highlighting always stretch across.


(-setup outline-minor-faces
  :disabled

  (:load-after outline outline-indent)
  (:with-hook outline-minor-mode-hook
    (:hook outline-minor-faces-mode)))

(-setup backline
  :disabled

  (:load-after outline outline-indent)
  (:when-loaded
    (advice-add 'outline-flag-region :after 'backline-update)))



(provide 'mod-old-ide)
;;; mod-old-ide.el ends here
