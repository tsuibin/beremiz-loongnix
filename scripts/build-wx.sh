#!/usr/bin/env bash
set -e
source /home/username/beremiz-rpm/env.sh
export PYTHONPATH=$BR/pydeps:$PYTHONPATH
export PATH=$BR/pydeps/bin:$PATH
cd $BR/work/wxPython-4.2.4
echo "=== build_wx begin $(date) ==="
python3 build.py build_wx --force_config \
  --prefix=$BR/wxinst \
  -j4 \
  > $BR/build_wx.log 2>&1
rc=$?
echo "=== build_wx rc=$rc $(date) ==="
tail -40 $BR/build_wx.log
exit $rc
