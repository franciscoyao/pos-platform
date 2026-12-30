"""Four-tier permission model matching Section 9 of the blueprint."""

from __future__ import annotations

from enum import Enum


class PermissionLevel(str, Enum):
    READ_ANALYSE = "read_analyse"
    CREATE_RECOMMEND = "create_recommend"
    RULE_CONTROLLED = "rule_controlled"
    APPROVAL_REQUIRED = "approval_required"


def evaluate_execution(level: PermissionLevel, *, auto_execute_rules: bool = True, approved: bool = False) -> tuple[bool, str]:
    """Return (allowed_now, reason)."""
    if level in (PermissionLevel.READ_ANALYSE, PermissionLevel.CREATE_RECOMMEND):
        return True, "automatic"
    if level is PermissionLevel.RULE_CONTROLLED:
        if auto_execute_rules or approved:
            return True, "rule_controlled"
        return False, "rule execution disabled; queued for approval"
    if approved:
        return True, "explicitly_approved"
    return False, "approval_required"
