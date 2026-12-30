"""Authenticated Go POS API client for Route A operational reads & writes."""

from __future__ import annotations

from typing import Any

import httpx


class PosGoClient:
    """Thin HTTP client over the central Go POS API."""

    def __init__(self, base_url: str, token: str = "", timeout: float = 15.0) -> None:
        self.base_url = base_url.rstrip("/")
        self.token = token
        self.timeout = timeout

    def _headers(self) -> dict[str, str]:
        headers = {"Accept": "application/json"}
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        return headers

    async def get_json(self, path: str, params: dict[str, Any] | None = None) -> Any:
        async with httpx.AsyncClient(timeout=self.timeout) as client:
            resp = await client.get(f"{self.base_url}{path}", headers=self._headers(), params=params)
            resp.raise_for_status()
            return resp.json()

    async def post_json(self, path: str, body: dict[str, Any]) -> Any:
        async with httpx.AsyncClient(timeout=self.timeout) as client:
            resp = await client.post(f"{self.base_url}{path}", headers=self._headers(), json=body)
            resp.raise_for_status()
            return resp.json()

    async def fetch_sync_snapshot(self, restaurant_id: str, from_date: str | None = None, to_date: str | None = None) -> dict[str, Any]:
        params: dict[str, str] = {"restaurantId": restaurant_id}
        if from_date:
            params["from"] = from_date
        if to_date:
            params["to"] = to_date
        return await self.get_json("/api/v1/ai-sync/snapshot", params=params)

    async def query_analytics_view(
        self,
        view_name: str,
        restaurant_id: str | None = None,
        from_date: str | None = None,
        to_date: str | None = None,
        limit: int = 200,
    ) -> dict[str, Any]:
        params: dict[str, Any] = {"limit": limit}
        if restaurant_id:
            params["restaurantId"] = restaurant_id
        if from_date:
            params["from"] = from_date
        if to_date:
            params["to"] = to_date
        return await self.get_json(f"/api/v1/analytics/views/{view_name}", params=params)

    async def submit_sync_operation(
        self,
        *,
        restaurant_id: str,
        idempotency_key: str,
        operation_type: str,
        payload: dict[str, Any],
    ) -> dict[str, Any]:
        return await self.post_json(
            "/api/v1/ai-sync/operations",
            {
                "restaurant_id": restaurant_id,
                "idempotency_key": idempotency_key,
                "operation_type": operation_type,
                "payload": payload,
            },
        )
