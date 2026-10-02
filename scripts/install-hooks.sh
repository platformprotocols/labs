#!/bin/bash
# Run once after cloning: makes scripts/check.sh run before every commit.
cd "$(git rev-parse --show-toplevel)" && printf '#!/bin/bash\nexec scripts/check.sh\n' > .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit && echo "pre-commit hook installed"
