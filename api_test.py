"""
简易后端接口测试工具（Python 3，依赖 requests）。
用法示例：
  python api_test.py --base http://localhost:8080 --login admin 123456 --whoami --list-products
  python api_test.py --base http://localhost:8080 --login user1 123456 --wallet --orders
"""

import argparse
import json
import sys
from typing import Any, Dict, Optional

import requests


class ApiClient:
    def __init__(self, base_url: str):
        self.base_url = base_url.rstrip("/")
        self.session = requests.Session()
        self.token: Optional[str] = None

    def _url(self, path: str) -> str:
        return f"{self.base_url}{path}"

    def _headers(self) -> Dict[str, str]:
        h = {"Content-Type": "application/json"}
        if self.token:
            h["Authorization"] = f"Bearer {self.token}"
        return h

    def login(self, username: str, password: str) -> Dict[str, Any]:
        resp = self.session.post(
            self._url("/api/auth/login"),
            headers=self._headers(),
            json={"username": username, "password": password},
            timeout=10,
        )
        resp.raise_for_status()
        data = resp.json()
        self.token = data.get("token")
        return data

    def list_products(self) -> Any:
        r = self.session.get(self._url("/api/products"), headers=self._headers(), timeout=10)
        r.raise_for_status()
        return r.json()

    def wallet_me(self) -> Any:
        r = self.session.get(self._url("/api/wallet/me"), headers=self._headers(), timeout=10)
        r.raise_for_status()
        return r.json()

    def my_orders(self) -> Any:
        r = self.session.get(self._url("/api/orders/mine"), headers=self._headers(), timeout=10)
        r.raise_for_status()
        return r.json()

    def admin_overview(self) -> Any:
        r = self.session.get(self._url("/api/admin/overview"), headers=self._headers(), timeout=10)
        r.raise_for_status()
        return r.json()


def pretty(obj: Any) -> str:
    try:
        return json.dumps(obj, ensure_ascii=False, indent=2)
    except Exception:
        return str(obj)


def main() -> None:
    parser = argparse.ArgumentParser(description="MK Menswear 后端接口测试")
    parser.add_argument("--base", default="http://localhost:8080", help="后端基地址")
    parser.add_argument("--login", nargs=2, metavar=("USER", "PWD"), help="登录账号密码")
    parser.add_argument("--list-products", action="store_true", help="列出商品")
    parser.add_argument("--wallet", action="store_true", help="查看钱包")
    parser.add_argument("--orders", action="store_true", help="查看我的订单/商家订单")
    parser.add_argument("--admin-overview", action="store_true", help="管理员概览")
    args = parser.parse_args()

    client = ApiClient(args.base)

    if args.login:
        u, p = args.login
        print(f"[login] {u}")
        data = client.login(u, p)
        print(pretty(data))

    if args.list_products:
        print("[products]")
        print(pretty(client.list_products()))

    if args.wallet:
        print("[wallet]")
        print(pretty(client.wallet_me()))

    if args.orders:
        print("[orders]")
        print(pretty(client.my_orders()))

    if args.admin_overview:
        print("[admin overview]")
        print(pretty(client.admin_overview()))

    if not any([args.list_products, args.wallet, args.orders, args.admin_overview]):
        parser.print_help()


if __name__ == "__main__":
    try:
        main()
    except requests.HTTPError as e:
        print(f"HTTPError: {e.response.status_code} {e.response.text}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)
