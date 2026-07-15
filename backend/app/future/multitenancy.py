import contextvars
from fastapi import Request, HTTPException, status

# Thread-safe ContextVar to store current tenant ID for database routing
tenant_context: contextvars.ContextVar[str] = contextvars.ContextVar("tenant_id", default="public")

def get_tenant_id(request: Request) -> str:
    """
    FastAPI Dependency:
    Extracts Tenant ID from request headers to support enterprise multi-tenant deployments.
    """
    tenant_id = request.headers.get("X-Tenant-ID")
    if not tenant_id:
        # Default to public tenant or require it depending on configuration
        return "public"
        
    # Set context variables value
    tenant_context.set(tenant_id)
    return tenant_id

def enforce_tenant_isolation(query_user_id: str, current_tenant: str) -> None:
    """
    Middleware security hook:
    Verifies target user records match active tenant namespaces.
    """
    # Simple simulation check
    if current_tenant != "public" and not query_user_id.startswith(current_tenant):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Access Denied: Resource belongs to tenant namespace '{current_tenant}'."
        )
