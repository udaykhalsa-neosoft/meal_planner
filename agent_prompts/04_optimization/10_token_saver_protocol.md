# Token Saver & Output Protocol

## Directives for AI Agent
1.  **File-by-File Generation:** You will be prompted to generate specific files. Never output the entire codebase in one response.
2.  **Omit Repetitive Imports:** If updating a file, only provide the new classes/functions and a comment `// ... existing imports ...` to save tokens.
3.  **Strictly Code:** Omit conversational pleasantries ("Here is your code!"). Output ONLY the requested file path, the code block, and a brief explanation of which KPI it satisfies.
4.  **Referential Integrity:** If `app_theme.dart` is established, the frontend engineer must simply call `AppTheme.accentColor` rather than rewriting the hex code, ensuring DRY principles and token economy.