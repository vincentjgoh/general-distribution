;; -*- lexical-binding: t; -*-

(defun xref-exclusion-predicate (arg)
  "Exclude certain backends from xref consideration"
  (when (eq arg #'etags--xref-backend) t)
  )

(defun company-backend-local-settings ()
  "Set the company backends so that lsp results are first, but
 code results are a backup. This allows for autocompletion
 without semantic evaluation, which can be useful if the lsp is
 busy or does not return results quickly enough."
  (setq-local company-backends
              '((company-capf :separate company-dabbrev-code)
                company-files)))

(defun company-backend-local-settings-alt ()
  "Set the company backends in such a way that text results are
included with lsp results. This may mean that text results are
the first results seen while the lsp queries are in flight."
  (setq-local company-backends
              '((company-capf :with company-dabbrev-code)
                company-files)))

(defun generic-coding-hooks()
  (company-mode t)
  (rainbow-delimiters-mode)
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
  )

(add-hook 'eglot-managed-mode-hook (lambda () (remove-hook 'flymake-diagnostic-functions 'eglot-flymake-backend)))
(with-eval-after-load "eglot"
  (add-to-list 'eglot-stay-out-of 'flymake)
  (add-to-list 'eglot-stay-out-of 'company-backends)
  (add-to-list 'eglot-server-programs
               '((c-mode c++-mode)
                 . ("clangd"
                    "-j=6"
                    "--background-index"
					"--background-index-priority=low"
                    "--completion-style=bundled"
					"--header-insertion=iwyu"
					"--log=verbose"
					"--limit-results=150"
					"--limit-references=150"
                    )))
  )

(defun xref-apropos-at-point ()
  "Looks up the symbol under the cursor. If there's a marked
region, use that instead."
  (interactive)
  (if (region-active-p)
	  (xref-find-apropos (buffer-substring-no-properties (mark) (point)))
	(xref-find-apropos (substring-no-properties (symbol-name (symbol-at-point))))))

(defun xref-symbol-at-point (&optional open-in-other)
  "Goes to the definition of the symbol under the cursor. If there's a marked
region, use that instead."
  (interactive)

  (let ((find-function (if open-in-other #'xref-find-definitions-other-window #'xref-find-definitions)))
	(if (region-active-p)
		(funcall find-function (buffer-substring-no-properties (mark) (point)))
	  (funcall find-function (substring-no-properties (symbol-name (symbol-at-point)))))))

;; Use this if you know the symbol is in an open buffer and you just want quick autocomplete without the lsp lookup time
(global-set-key "\M-i" 'company-dabbrev-code)
