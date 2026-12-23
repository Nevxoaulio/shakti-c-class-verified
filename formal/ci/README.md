# Running the full proof set in CI

The complete run (about 54 jobs, one wave on CI runners) can use a temporary/CI repository so that the project history is not touched:

    mkdir ~/formal-farm && cd ~/formal-farm
    cp -a <project>/formal/farm farm ; mkdir -p formal .github/workflows
    cp -a <project>/formal/core <project>/formal/config formal/ ; cp <project>/formal/ci/farm.yml .github/workflows/
    git init -q -b main && git add -A && git commit -qm farm
    gh repo create formal-farm --public --source . --push        # the push starts the run

Download the results with `gh run download <run id> -p 'result-*' -D results`, then `python3 farm/report.py results` or `python3 farm/make_docs.py results`. Reduce the run with the workflow input `filter` (regex on job ids from `farm/queue.txt`).
Pinned inputs: OSS CAD Suite 2026-12-20, riscv-formal `c992aa61fdfe0846c5ed90324c596202a1c69b76`, project RTL commit set in `farm/fetch.sh`. Delete the temporary repository after downloading the results if desired.
