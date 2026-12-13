#!/usr/bin/env bash
set -e
source /home/username/beremiz-rpm/env.sh
export PYTHONPATH=$BR/pydeps:$PYTHONPATH
export PATH=$BR/pydeps/bin:$PATH
cd $BR/work/wxPython-4.2.4
python3 build.py build_wx --prefix=$BR/wxinst -j4 > $BR/build_wx2.log 2>&1
rc=$?; echo "rc=$rc $(date)"; tail -30 $BR/build_wx2.log; exit $rc
