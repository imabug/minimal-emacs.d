;;; post-init.el --- DESCRIPTION -*- no-byte-compile: t; lexical-binding: t; -*-
;;; Commentary:
;;; Code:
;; User info
(setq user-full-name "Eugene Mah"
      user-mail-address "eugenemah@gmail.com"
      user-login-name "eugenem")
(setenv "SHELL" "/bin/fish")

;; General settings
(setq calendar-week-start-day 1)                ; Calendar week starts Monday
(setq display-time-day-and-date t
      display-time-24hr-format t)
(setq require-final-newline t
      use-short-answers t)
(setq visible-bell t)

;; Electric-pair options
(setq electric-pair-preserve-balance t
      electric-pair-delete-adjacent-pairs t)

(prefer-coding-system 'utf-8)
(setq mode-line-position-column-line-format '("%l:%C"))
;; Set the maximum level of syntax highlighting for Tree-sitter modes
(setq treesit-font-lock-level 4)

(add-hook 'text-mode-hook 'turn-on-visual-line-mode)
(add-hook 'text-mode-hook 'auto-fill-mode)

;; Constrain vertical cursor movement to lines within the buffer
(setq dired-movement-style 'bounded-files)

;; Dired buffers: Automatically hide file details (permissions, size,
;; modification date, etc.) and all the files in the `dired-omit-files' regular
;; expression for a cleaner display.
(add-hook 'dired-mode-hook #'dired-hide-details-mode)

;; Hide files from dired
(setq dired-omit-files (concat "\\`[.]\\'"
                               "\\|\\(?:\\.js\\)?\\.meta\\'"
                               "\\|\\.\\(?:elc|a\\|o\\|pyc\\|pyo\\|swp\\|class\\)\\'"
                               "\\|^\\.DS_Store\\'"
                               "\\|^\\.\\(?:svn\\|git\\)\\'"
                               "\\|^\\.ccls-cache\\'"
                               "\\|^__pycache__\\'"
                               "\\|^\\.project\\(?:ile\\)?\\'"
                               "\\|^flycheck_.*"
                               "\\|^flymake_.*"))
(add-hook 'dired-mode-hook #'dired-omit-mode)

;; dired: Group directories first
(with-eval-after-load 'dired
  (let ((args "--group-directories-first -ahlv"))
    (when (or (eq system-type 'darwin) (eq system-type 'berkeley-unix))
      (if-let* ((gls (executable-find "gls")))
          (setq insert-directory-program gls)
        (setq args nil)))
    (when args
      (setq dired-listing-switches args))))

;; Backup settings
(setopt backup-directory-alist '(("." . "~/.config/emacs/backups"))
        delete-old-versions t
        version-control t
        vc-make-backup-files t
        auto-save-timeout 120
        auto-save-file-name-transforms '((".*" "~/.config/emacs/auto-save-list" t)))

;; Enables visual indication of minibuffer recursion depth after initialization.
(minibuffer-depth-indicate-mode 1)

;; This ensures that pressing Enter will insert a new line and indent it.
(global-set-key (kbd "RET") #'newline-and-indent)

;; Mouse button bindings
(keymap-global-set "<mouse-2>" 'mark-whole-buffer)    ; wheel button
(keymap-global-set "<mouse-6>" 'backward-word)        ; thumb wheel up
(keymap-global-set "<mouse-7>" 'forward-word)         ; thumb wheel down
(keymap-global-set "<mouse-8>" 'scroll-up-command)    ; forward thumb button
(keymap-global-set "<mouse-9>" 'scroll-down-command)  ; back thumb button
(keymap-global-set "<mouse-10>" 'list-buffers)

;; Fonts
(defvar em/default-font-size 110)
(defvar em/default-variable-font-size 110)
(add-to-list 'default-frame-alist '(font . "Fira Code"))
(set-face-attribute 'default nil
		            :font "Fira Code"
                    :weight 'normal
		            :height em/default-font-size)
(set-face-attribute 'fixed-pitch nil
		            :font "Fira Code"
                    :weight 'normal
		            :height em/default-font-size)
(set-face-attribute 'variable-pitch nil
	                :font "Cantarell"
	                :height em/default-variable-font-size
	                :weight 'normal)

;; Activate modes
(electric-pair-mode 1)                            ; Enable electric-pair mode
(display-time-mode 1)                             ; Display time in the mode line
(abbrev-mode 1)                                   ; Enable abbrev mode
(column-number-mode 1)                            ; Show column numbers
(show-paren-mode 1)                               ; Highlight matching parens
(global-display-line-numbers-mode 1)
(load-theme 'tron-legacy t)
(setq tron-legacy-theme-vivid-cursor t)

;; The Emacs server allows external programs such as `emacsclient' to connect to
;; a single running instance of Emacs. This makes it possible to open files in
;; the existing session rather than starting a new Emacs process each time.
;;
;; Once the server is running, the `emacsclient' command can be used in the
;; terminal to open files in the active Emacs session. For example, running the
;; following command opens the file in the existing Emacs frame without blocking
;; the terminal process.
;;   emacsclient -n filename.txt
;;
(use-package server
  :ensure nil
  :if (not (daemonp))
  :preface
  (defun my-server-start ()
    "Start the Emacs server if no server process is currently active."
    (unless (server-running-p)
      (server-start)))
  :init
  ;; Defer starting the server until after Emacs has finished initializing
  (add-hook 'emacs-startup-hook #'my-server-start))

;; Native compilation enhances Emacs performance by converting Elisp code into
;; native machine code, resulting in faster execution and improved
;; responsiveness.
;;
;; Ensure adding the following compile-angel code at the very beginning
;; of your `~/.emacs.d/post-init.el` file, before all other packages.
(use-package compile-angel
  :demand t
  :config
  ;; Set `compile-angel-verbose' to nil to disable compile-angel messages.
  ;; (When set to nil, compile-angel won't show which file is being compiled.)
  (setq compile-angel-verbose t)

  ;; The following directive prevents compile-angel from compiling your init
  ;; files. If you choose to remove this push to `compile-angel-excluded-files'
  ;; and compile your pre/post-init files, ensure you understand the
  ;; implications and thoroughly test your code. For example, if you're using
  ;; the `use-package' macro, you'll need to explicitly add:
  ;; (eval-when-compile (require 'use-package))
  ;; at the top of your init file.
  (push "/init.el" compile-angel-excluded-files)
  (push "/early-init.el" compile-angel-excluded-files)
  (push "/pre-init.el" compile-angel-excluded-files)
  (push "/post-init.el" compile-angel-excluded-files)
  (push "/pre-early-init.el" compile-angel-excluded-files)
  (push "/post-early-init.el" compile-angel-excluded-files)

  ;; A local mode that compiles .el files whenever the user saves them.
  ;; (add-hook 'emacs-lisp-mode-hook #'compile-angel-on-save-local-mode)

  ;; A global mode that compiles .el files prior to loading them via `load' or
  ;; `require'. Additionally, it compiles all packages that were loaded before
  ;; the mode `compile-angel-on-load-mode' was activated.
  (compile-angel-on-load-mode 1))

;; Delete selected text upon insertion
(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))

;; Use doom modeline
(use-package doom-modeline
  :ensure t
  :custom
  (doom-modeline-time-icon nil)
  (doom-modeline-time-live-icon nil)
  (doom-modeline-column-zero-based nil)
  :hook (after-init . doom-modeline-mode))

;; Set up for utility packages
(use-package ligature
  :demand t
  :config
  ;; Enable the "www" ligature in every possible major mode
  (ligature-set-ligatures 't '("www"))
  ;; Enable all Cascadia and Fira Code ligatures in programming modes
  (ligature-set-ligatures
   'prog-mode '(;; == === ==== => =| =>>=>=|=>==>> ==< =/=//=// =~
                ;; =:= =!=
                ("=" (rx (+ (or ">" "<" "|" "/" "~" ":" "!" "="))))
                ;; ;; ;;;
                (";" (rx (+ ";")))
                ;; && &&&
                ("&" (rx (+ "&")))
                ;; !! !!! !. !: !!. != !== !~
                ("!" (rx (+ (or "=" "!" "\." ":" "~"))))
                ;; ?? ??? ?:  ?=  ?.
                ("?" (rx (or ":" "=" "\." (+ "?"))))
                ;; %% %%%
                ("%" (rx (+ "%")))
                ;; |> ||> |||> ||||> |] |} || ||| |-> ||-||
                ;; |->>-||-<<-| |- |== ||=||
                ;; |==>>==<<==<=>==//==/=!==:===>
                ("|" (rx (+ (or ">" "<" "|" "/" ":" "!" "}" "\]" "-" "=" ))))
                ;; \\ \\\ \/
                ("\\" (rx (or "/" (+ "\\"))))
                ;; ++ +++ ++++ +>
                ("+" (rx (or ">" (+ "+"))))
                ;; :: ::: :::: :> :< := :// ::=
                (":" (rx (or ">" "<" "=" "//" ":=" (+ ":"))))
                ;; // /// //// /\ /* /> /===:===!=//===>>==>==/
                ("/" (rx (+ (or ">"  "<" "|" "/" "\\" "\*" ":" "!" "="))))
                ;; .. ... .... .= .- .? ..= ..<
                ("\." (rx (or "=" "-" "\?" "\.=" "\.<" (+ "\."))))
                ;; -- --- ---- -~ -> ->> -| -|->-->>->--<<-|
                ("-" (rx (+ (or ">" "<" "|" "~" "-"))))
                ;; *> */ *)  ** *** ****
                ("*" (rx (or ">" "/" ")" (+ "*"))))
                ;; www wwww
                ("w" (rx (+ "w")))
                ;; <> <!-- <|> <: <~ <~> <~~ <+ <* <$ </  <+> <*>
                ;; <$> </> <|  <||  <||| <|||| <- <-| <-<<-|-> <->>
                ;; <<-> <= <=> <<==<<==>=|=>==/==//=!==:=>
                ;; << <<< <<<<
                ("<" (rx (+ (or "\+" "\*" "\$" "<" ">" ":" "~"  "!" "-"  "/" "|" "="))))
                ;; >: >- >>- >--|-> >>-|-> >= >== >>== >=|=:=>>
                ;; >> >>> >>>>
                (">" (rx (+ (or ">" "<" "|" "/" ":" "=" "-"))))
                ;; #: #= #! #( #? #[ #{ #_ #_( ## ### #####
                ("#" (rx (or ":" "=" "!" "(" "\?" "\[" "{" "_(" "_" (+ "#"))))
                ;; ~~ ~~~ ~=  ~-  ~@ ~> ~~>
                ("~" (rx (or ">" "=" "-" "@" "~>" (+ "~"))))
                ;; __ ___ ____ _|_ __|____|_
                ("_" (rx (+ (or "_" "|"))))
                ;; Fira code: 0xFF 0x12
                ("0" (rx (and "x" (+ (in "A-F" "a-f" "0-9")))))
                ;; Fira code:
                "Fl"  "Tl"  "fi"  "fj"  "fl"  "ft"
                ;; The few not covered by the regexps.
                "{|"  "[|"  "]#"  "(*"  "}#"  "$>"  "^="))
  :hook (prog-mode . global-ligature-mode))

;; Rainbow-delimiters
(use-package rainbow-delimiters
  :demand t
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package which-key
  :ensure nil
  :init
  (setq which-key-idle-delay 1.5)
  (setq which-key-idle-secondary-delay 0.25)
  (setq which-key-add-column-padding 1)
  (setq which-key-max-description-length 40)
  :config
  (which-key-setup-side-window-right-bottom)
  (which-key-mode 1))

;; Helm
(use-package helm
  :custom
  (helm-apropos-fuzzy-match t)
  (helm-autoresize-mode t)
  (helm-display-buffer-default-height 20)
  (helm-lisp-fuzzy-completion t)
  (helm-locate-fuzzy-match t)
  (helm-M-x-fuzzy-match t)
  (helm-M-x-show-short-doc t)
  (helm-move-to-line-cycle-in-source t)
  (helm-scroll-amount 10)
  (helm-split-window-default-side "right")
  :bind
  ("C-c h" . helm-command-prefix)
  ("M-x" . helm-M-x)
  ("C-x C-f" . helm-find-files)
  ("M-y" . helm-show-kill-ring)
  ("C-x b" . helm-mini)
  :hook (after-init . helm-mode))
;; Helm key bindings
(global-unset-key (kbd "C-x c"))

;; Company for completions
(use-package company
  :custom
  (company-backends '(company-capf
                      company-dabbrev-code
                      company-keywords
                      company-clang))
  (company-frontends '(company-pseudo-tooltip-unless-just-one-frontend-with-delay
                       company-preview-frontend
                       company-echo-metadata-frontend))
  (company-format-margin-function 'company-vscode-dark-icons-margin)
  (company-global-modes '(not shell-mode eaf-mode))
  (company-idle-delay 0.1)
  (company-minimum-prefix-length 3)
  (company-show-numbers t)
  (company-tooltip-align-annotations t)
  (company-require-match nil)
  (company-selection-wrap-around t)
  :bind
  (:map company-active-map
        ("<tab>" . company-complete-selection))
  :hook (after-init . global-company-mode))

;; Auto-revert in Emacs is a feature that automatically updates the
;; contents of a buffer to reflect changes made to the underlying file
;; on disk.
(use-package autorevert
  :ensure nil
  :init
  ;; (setq auto-revert-verbose t)
  (setq auto-revert-interval 3)
  (setq auto-revert-remote-files nil)
  (setq auto-revert-use-notify t)
  (setq auto-revert-avoid-polling nil)
  (global-auto-revert-mode 1))

;; Recentf is an Emacs package that maintains a list of recently
;; accessed files, making it easier to reopen files you have worked on
;; recently.
(use-package recentf
  :ensure nil
  :init
  (setq recentf-auto-cleanup (if (daemonp) 300 'never))
  (setq recentf-exclude
        (list "\\.tar$" "\\.tbz2$" "\\.tbz$" "\\.tgz$" "\\.bz2$"
              "\\.bz$" "\\.gz$" "\\.gzip$" "\\.xz$" "\\.zip$"
              "\\.7z$" "\\.rar$"
              "COMMIT_EDITMSG\\'"
              "\\.\\(?:gz\\|gif\\|svg\\|png\\|jpe?g\\|bmp\\|xpm\\)$"
              "-autoloads\\.el$" "autoload\\.el$"))
  ;; Enable `recentf-mode'
  (recentf-mode 1)

  :config
  ;; A cleanup depth of -90 ensures that `recentf-cleanup' runs before
  ;; `recentf-save-list', allowing stale entries to be removed before the list
  ;; is saved by `recentf-save-list', which is automatically added to
  ;; `kill-emacs-hook' by `recentf-mode'.
  (add-hook 'kill-emacs-hook #'recentf-cleanup -90))

;; savehist is an Emacs feature that preserves the minibuffer history between
;; sessions. It saves the history of inputs in the minibuffer, such as commands,
;; search strings, and other prompts, to a file. This allows users to retain
;; their minibuffer history across Emacs restarts.
(use-package savehist
  :ensure nil
  :init
  (setq savehist-file "~/.config/emacs/savehist")
  (setq history-delete-duplicates t
        history-length 50)
  (setq savehist-autosave-interval 600
        savehist-save-minibuffer-history t
        savehist-additional-variables '(kill-ring
                                        search-ring
                                        regexp-search-ring))
  (savehist-mode 1))

;; Enable `auto-save-mode' to prevent data loss. Use `recover-file' or
;; `recover-session' to restore unsaved changes.
(setq auto-save-default t
      auto-save-interval 300 ; Trigger an auto-save after 300 keystrokes
      auto-save-timeout 30   ; Trigger an auto-save 30 seconds of idle time.
      )

;; Flycheck
(use-package flycheck
  :custom
  (flycheck-idle-change-delay 1)
  (flycheck-error-list-minimum-level 'warning)
  :hook (after-init . global-flycheck-mode))

;; Highlight uncommitted changes using diff-hl
(use-package diff-hl
  :commands (diff-hl-mode
             global-diff-hl-mode)
  :hook (prog-mode . diff-hl-mode)
  :init
  (setq diff-hl-flydiff-delay 0.4)  ; Faster
  (setq diff-hl-show-staged-changes nil)  ; Realtime feedback
  (setq diff-hl-update-async t)  ; Do not block Emacs
  (setq diff-hl-global-modes '(not pdf-view-mode image-mode)))

;; Magit
(use-package magit
  :custom
  (magit-credential-cache-daemon-socket nil)
  (magit-refresh-status-buffer nil)
  (magit-auto-revert-mode t)
  (magit-define-global-key-bindings t)
  :bind
  ("C-c C-g s" . magit-status)
  ("C-c C-g d" . magit-diff)
  ("C-c C-g D" . magit-diff-unstaged)
  ("C-c C-g S" . magit-stage)
  ("C-c C-g U" . magit-unstage)
  ("C-c C-g c" . magit-commit)
  ("C-c C-g p" . magit-push)
  ("C-c C-g P" . magit-pull)
  ("C-c C-g f" . magit-fetch)
  ("C-c C-g l" . magit-log)
  ("C-c C-g b" . magit-branch)
  ("C-c C-g t" . magit-tag))

;; Org mode
(use-package org
  :commands (org-mode org-version)
  :mode
  ("\\.org\\'" . org-mode)
  :init
  (setq org-startup-indented t
        org-adapt-indentation nil)
  :custom
  (org-directory "~/org/")
  (org-agenda-files (list "~/org/todo.org"))
  (org-default-notes-file "~/org/notes.org")
  (org-archive-location "~/org/archive/")
  (org-enable-github-support t)
  (org-enable-journal-support t)
  (org-log-done 'time-date)
  (org-startup-truncated nil)
  (org-use-speed-commands t)
  (org-return-follows-link t)
  (org-tag-alist '(("WORK" . ?W)
                   ("home" . ?h)
                   ("lab" . ?l)
                   ("research" . ?r)
                   ("dogs" . ?d)
                   ("radioclub" . ?C)))
  (org-capture-templates '(("t" "Todo"
                            entry (file+headline "todo.org" "Tasks")
                            "** TODO %?\n %i\n %a")
                           ("a" "Appointment"
                            entry (file+headline "todo.org" "Calendar")
                            "** APPT %^{Description} %^g\n %?\n Added: %U")
                           ("j" "Journal entry"
                            entry (file+olp+datetree "~/org/journal/journal.org")
                            "* %?\nEntered on %U\n %i\n %a")
                           ("n" "Notes"
                            entry (file+olp+datetree "notes.org")
                            "* %^{Description} %^g %?\n Added: %U")
                           ("s" "Scractchpad"
                            entry (file+olp+datetree "scratchpad.org" "Scratchpad")
                            "** %^{Description} %^g %?\n Added: %U")
                           ("l" "Lab book"
                            entry (file+olp+datetree "PhD/notes.org")
                            "* %U\n %?\n %i\n %a"))))

;; Programming modes
;; tree-sitter
(setq treesit-language-source-alist
      '((arduino "https://github.com/tree-sitter-grammars/tree-sitter-arduino")
        (bash "https://github.com/tree-sitter/tree-sitter-bash")
        (c "https://github.com/tree-sitter/tree-sitter-c")
        (cmake "https://github.com/uyha/tree-sitter-cmake")
        (cpp "https://github.com/tree-sitter/tree-sitter-cpp")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (elisp "https://github.com/Wilfred/tree-sitter-elisp")
        (go "https://github.com/tree-sitter/tree-sitter-go")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (java "https://github.com/tree-sitter/tree-sitter-java")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
        (jsdoc "https://github.com/tree-sitter/tree-sitter-jsdoc")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (julia "https://github.com/tree-sitter/tree-sitter-julia")
        (make "https://github.com/alemuller/tree-sitter-make")
        (markdown "https://github.com/ikatyang/tree-sitter-markdown")
        (php "https://github.com/tree-sitter/tree-sitter-php" "master" "php/src")
        (phpdoc "https://github.com/claytonrcarter/tree-sitter-phpdoc")
        (python "https://github.com/tree-sitter/tree-sitter-python")
        (rust "https://github.com/tree-sitter/tree-sitter-rust")
        (toml "https://github.com/tree-sitter/tree-sitter-toml")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (yaml "https://github.com/ikatyang/tree-sitter-yaml")))

(setq major-mode-remap-alist
      '((bash-mode . bash-ts-mode)
        (c-mode . c-ts-mode)
        (cmake-mode . cmake-ts-mode)
        (cpp-mode . cpp-ts-mode)
        (css-mode . css-ts-mode)
        (go-mode . go-ts-mode)
        (java-mode . java-ts-mode)
        (javascript-mode . javascript-ts-mode)
        (json-mode . json-ts-mode)
        (markdown-mode . markdown-ts-mode)
        (php-mode . php-ts-mode)
        (python-mode . python-ts-mode)
        (rust-mode . rust-ts-mode)
        (toml-mode . toml-ts-mode)
        (yaml-mode . yaml-ts-mode)))

(setq treesit-load-name-override-list '((gomod "libtree-sitter-go")))

;; Set up the Language Server Protocol (LSP) servers using Eglot.
(use-package eglot
  :ensure nil
  :commands (eglot-ensure
             eglot-rename
             eglot-format-buffer)
  :init
  (setq eglot-autoshutdown t
        eglot-events-buffer-config '(:size 0 :format short)
        eglot-sync-connect nil
        lsp-phpactor-path "~/bin/phpactor")
  :config
  ;; Initialization options for Intelephense
  ;; (setq-default eglot-workspace-configuration
  ;;               '((:intelephense
  ;;                  :files (:maxSize 5000000)
  ;;                  :environment (:phpVersion "8.5")
  ;;                  :format (:enable t))))
  ;; (setq eglot-connect-timeout 60
  ;;       eglot-events-buffer-size 0)
  ;; Configure Eglot to enable or disable certain options for the pylsp server
  ;; in Python development. (Note that a third-party tool,
  ;; https://github.com/python-lsp/python-lsp-server, must be installed),
  (setq-default eglot-workspace-configuration
                `(:pylsp (:plugins
                          (;; Fix imports and syntax using `eglot-format-buffer`
                           :isort (:enabled t)
                           :autopep8 (:enabled t)

                           ;; Syntax checkers (works with Flymake)
                           :pylint (:enabled t)
                           :pycodestyle (:enabled t)
                           :flake8 (:enabled t)
                           :pyflakes (:enabled t)
                           :pydocstyle (:enabled t)
                           :mccabe (:enabled t)

                           :yapf (:enabled :json-false)
                           :rope_autoimport (:enabled :json-false)))))
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions)
              ("C-c f" . eglot-format-buffer)
              ("M-." . xref-find-definitions)
              ("M-," . xref-go-back))
  :hook
  (php-mode . eglot-ensure)
  (php-ts-mode . eglot-ensure)
  (python-mode . eglot-ensure)
  (python-ts-mode . eglot-ensure))
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(php-mode . ("phpactor" "language-server")))
  (add-to-list 'eglot-server-programs
               '(php-ts-mode . ("phpactor" "language-server"))))

;; Enables automatic indentation of code while typing
(use-package aggressive-indent
  :commands aggressive-indent-mode
  :hook
  (emacs-lisp-mode . aggressive-indent-mode))

;; Highlights function and variable definitions in Emacs Lisp mode
(use-package highlight-defined
  :commands highlight-defined-mode
  :hook
  (emacs-lisp-mode . highlight-defined-mode))

;; Prevent parenthesis imbalance
(use-package paredit
  :commands paredit-mode
  :hook
  (emacs-lisp-mode . paredit-mode)
  :config
  (define-key paredit-mode-map (kbd "RET") nil))

;; Displays visible indicators for page breaks
(use-package page-break-lines
  :commands (page-break-lines-mode
             global-page-break-lines-mode)
  :hook
  (emacs-lisp-mode . page-break-lines-mode))

;; Provides functions to find references to functions, macros, variables,
;; special forms, and symbols in Emacs Lisp
(use-package elisp-refs
  :commands (elisp-refs-function
             elisp-refs-macro
             elisp-refs-variable
             elisp-refs-special
             elisp-refs-symbol))
;; A file and project explorer for Emacs that displays a structured tree
;; layout, similar to file browsers in modern IDEs. It functions as a sidebar
;; in the left window, providing a persistent view of files, projects, and
;; other elements.
(use-package treemacs
  :commands (treemacs
             treemacs-select-window
             treemacs-delete-other-windows
             treemacs-select-directory
             treemacs-bookmark
             treemacs-find-file
             treemacs-find-tag)

  :bind
  (:map global-map
        ("M-0"       . treemacs-select-window)
        ("C-x t 1"   . treemacs-delete-other-windows)
        ("C-x t t"   . treemacs)
        ("C-x t d"   . treemacs-select-directory)
        ("C-x t B"   . treemacs-bookmark)
        ("C-x t C-t" . treemacs-find-file)
        ("C-x t M-t" . treemacs-find-tag))

  :init
  (with-eval-after-load 'winum
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))

  :config
  (setq treemacs-collapse-dirs                   (if treemacs-python-executable 3 0)
        treemacs-deferred-git-apply-delay        0.5
        treemacs-directory-name-transformer      #'identity
        treemacs-display-in-side-window          t
        treemacs-eldoc-display                   'simple
        treemacs-file-event-delay                2000
        treemacs-file-extension-regex            treemacs-last-period-regex-value
        treemacs-file-follow-delay               0.2
        treemacs-file-name-transformer           #'identity
        treemacs-follow-after-init               t
        treemacs-expand-after-init               t
        treemacs-find-workspace-method           'find-for-file-or-pick-first
        treemacs-git-command-pipe                ""
        treemacs-goto-tag-strategy               'refetch-index
        treemacs-header-scroll-indicators        '(nil . "^^^^^^")
        treemacs-hide-dot-git-directory          t
        treemacs-indentation                     2
        treemacs-indentation-string              " "
        treemacs-is-never-other-window           nil
        treemacs-max-git-entries                 5000
        treemacs-missing-project-action          'ask
        treemacs-move-files-by-mouse-dragging    t
        treemacs-move-forward-on-expand          nil
        treemacs-no-png-images                   nil
        treemacs-no-delete-other-windows         t
        treemacs-project-follow-cleanup          nil
        treemacs-persist-file                    (expand-file-name ".cache/treemacs-persist" user-emacs-directory)
        treemacs-position                        'left
        treemacs-read-string-input               'from-child-frame
        treemacs-recenter-distance               0.1
        treemacs-recenter-after-file-follow      nil
        treemacs-recenter-after-tag-follow       nil
        treemacs-recenter-after-project-jump     'always
        treemacs-recenter-after-project-expand   'on-distance
        treemacs-litter-directories              '("/node_modules" "/.venv" "/.cask")
        treemacs-project-follow-into-home        nil
        treemacs-show-cursor                     nil
        treemacs-show-hidden-files               t
        treemacs-silent-filewatch                nil
        treemacs-silent-refresh                  nil
        treemacs-sorting                         'alphabetic-asc
        treemacs-select-when-already-in-treemacs 'move-back
        treemacs-space-between-root-nodes        t
        treemacs-tag-follow-cleanup              t
        treemacs-tag-follow-delay                1.5
        treemacs-text-scale                      nil
        treemacs-user-mode-line-format           nil
        treemacs-user-header-line-format         nil
        treemacs-wide-toggle-width               70
        treemacs-width                           35
        treemacs-width-increment                 1
        treemacs-width-is-initially-locked       t
        treemacs-workspace-switch-cleanup        nil)

  ;; The default width and height of the icons is 22 pixels. If you are
  ;; using a Hi-DPI display, uncomment this to double the icon size.
  ;; (treemacs-resize-icons 44)

  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-fringe-indicator-mode 'always)

  ;;(when treemacs-python-executable
  ;;  (treemacs-git-commit-diff-mode t))

  (pcase (cons (not (null (executable-find "git")))
               (not (null treemacs-python-executable)))
    (`(t . t)
     (treemacs-git-mode 'deferred))
    (`(t . _)
     (treemacs-git-mode 'simple)))

  (treemacs-hide-gitignored-files-mode nil))

;; Fish shell
(use-package fish-mode
  :commands fish-mode
  :mode("\\.fish\\'" . fish-mode)
  :custom
  (fish-enable-auto-indent t))

;; The markdown-mode package provides a major mode for Emacs for syntax
;; highlighting, editing commands, and preview support for Markdown documents.
;; It supports core Markdown syntax as well as extensions like GitHub Flavored
;; Markdown (GFM).
(use-package markdown-mode
  :commands (gfm-mode
             gfm-view-mode
             markdown-mode
             markdown-view-mode)
  :mode (("\\.markdown\\'" . markdown-mode)
         ("\\.md\\'" . markdown-mode)
         ("README\\.md\\'" . gfm-mode))
  :bind
  (:map markdown-mode-map
        ("C-c C-e" . markdown-do)))

;; php-ts-mode
(use-package php-ts-mode
  :ensure nil
  :mode ("\\.php\\'" "\\.phtml\\'")
  :hook (php-ts-mode . eglot-ensure))
(use-package reformatter
  :ensure t
  :config
  (reformatter-define php-cs-fix
                      :program "/usr/bin/php-cs-fixer"
                      :args (list "fix" "--using-cache=no" "-"))
  :hook
  (php-mode . php-cs-fixer-on-save-mode)
  (php-ts-mode . php-cs-fix-on-save-mode))
(use-package flymake-phpstan
  :ensure t
  :hook
  (php-mode . flymake-phpstan-turn-on)
  (php-ts-mode . flymake-phpstan-turn-on))

;; Advent of Code mode
(use-package advent-mode
  :vc (:url "https://github.com/vkazanov/advent-mode")
  :custom
  ;; REQUIRED: where your AoC solutions live
  (advent-root-dir "~/workspace/AoC")
  ;; OPTIONAL: Copy these into each new day directory (absolute or
  ;; relative to advent-root-dir)
  ;; (advent-new-files '("solution.py" "aoc.py"))
  ;; OPTIONAL: prefix key for all Advent Mode commands
  (advent-keymap-prefix "C-c a")
  :config
  ;; Enable advent-mode when possible in files under advent-root-dir.
  ;; Otherwise, advent-mode can be enabled locally using
  ;; .dir-locals.el.
  (global-advent-mode 1))

;; Define a minor mode to hold some of my keybindings
(define-minor-mode em-keymaps-mode
  "Personal keybindings."
  :init-value nil
  :global t
  :keymap (let ((map (make-sparse-keymap)))
            ;; Emacs frame-related keybindings
            (define-key map (kbd "C-c C-f d") 'delete-frame)
            (define-key map (kbd "C-c C-f n") 'make-frame)
            (define-key map (kbd "C-c C-f o") 'other-frame)
            (define-key map (kbd "C-c C-f l") 'lower-frame)
            (define-key map (kbd "C-c C-f r") 'raise-frame)
            ;; Org-mode keybindings
            (define-key map (kbd "C-c l") #'org-store-link)
            (define-key map (kbd "C-c a") #'org-agenda)
            (define-key map (kbd "C-c c") #'org-capture)
            (define-key map (kbd "C-c .") #'org-time-stamp)
            (define-key map (kbd "C-c ,") #'org-time-stamp-inactive)
            ;; EasyPG interface for GPG
            (define-key map (kbd "C-c M-e l") 'epa-list-keys)
            (define-key map (kbd "C-c M-e L") 'epa-list-secret-keys)
            (define-key map (kbd "C-c M-e v") 'epa-verify-region)
            (define-key map (kbd "C-c M-e V") 'epa-verify-file)
            (define-key map (kbd "C-c M-e d") 'epa-decrypt-region)
            (define-key map (kbd "C-c M-e D") 'epa-decrypt-file)
            (define-key map (kbd "C-c M-e e") 'epa-encrypt-region)
            (define-key map (kbd "C-c M-e E") 'epa-encrypt-file)
            (define-key map (kbd "C-c M-e s") 'epa-sign-region)
            (define-key map (kbd "C-c M-e S") 'epa-sign-file)
            ;; Other keybindings
            (define-key map (kbd "C-c ;") 'comment-or-uncomment-region)
            (define-key map (kbd "<escape>") 'keyboard-escape-quit)
            (define-key map (kbd "C-c C-a") 'mark-whole-buffer)
            (define-key map (kbd "C-c C-p") 'mark-paragraph)
            map))
(add-hook 'after-init-hook 'em-keymaps-mode)
(em-keymaps-mode 1)

(provide 'post-init)
;;; post-init.el ends here
