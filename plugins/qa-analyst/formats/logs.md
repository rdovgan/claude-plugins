# Format `logs` -> `log-stats.md`

What the logs say in numbers. The reader is QA on an incident. Written only when the task has logs.

## Template

~~~markdown
# Log statistics: {{KEY}}

**{{main error}}: {{n}} times from {{first}} to {{last}}, {{still happening / stopped}}; lines up with {{deploy, commit, partner event or "nothing found"}}**

## Conclusions
- {{what the main error means for the user}}
- {{which errors are noise}}
- {{what the numbers prove and what they only suggest}}

## Errors by type
| Error (masked pattern) | Service | Count | First | Last | Share of requests |
| --- | --- | --- | --- | --- | --- |

## By hour
| Hour | Errors | Requests | Event |
| --- | --- | --- | --- |

## Key lines
```
{{up to 5 masked lines, each with file:line}}
```

Counts from: `{{grep / zgrep command}}` on {{files, period}}
~~~

## Checks

- The bold result line comes first, then `## Conclusions` before the tables.
- Write "lines up with", not "caused by", unless the evidence shows the cause.
- Every count can be re-run with the command given.
- No program code.
- No more than 60 lines.
