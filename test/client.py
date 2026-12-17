"""ZODB round trip against a running ZEO server.

Usage: client.py HOST PORT write|verify
"""
import sys
import tempfile
import time

import transaction
import ZODB
from BTrees.OOBTree import OOBTree
from ZEO import client
from ZODB.blob import Blob

host, port, mode = sys.argv[1], int(sys.argv[2]), sys.argv[3]
storage = client((host, port), blob_dir=tempfile.mkdtemp(), wait_timeout=30)
db = ZODB.DB(storage)
conn = db.open()
root = conn.root()

if mode == "write":
    root["tree"] = OOBTree({i: str(i) for i in range(1000)})
    blob = Blob()
    with blob.open("w") as f:
        f.write(b"hello blob")
    root["blob"] = blob
    transaction.commit()
    root["tree"][0] = "changed"
    transaction.commit()
    db.pack(time.time())
    print("write: ok")
elif mode == "verify":
    assert root["tree"][0] == "changed", root["tree"][0]
    assert len(root["tree"]) == 1000
    with root["blob"].open() as f:
        assert f.read() == b"hello blob"
    print("verify: ok")
else:
    sys.exit(f"unknown mode {mode}")

conn.close()
db.close()
