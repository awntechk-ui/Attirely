


from dns import name
import json
import uuid
from pathlib import Path

from fastapi import (
    APIRouter,
    Depends,
    File,
    Form,
    HTTPException,
    UploadFile,
)

from app.core.auth_dependency import get_current_user
from app.core.supabase import supabase_admin as supabase


router = APIRouter(
    prefix="/outfits",
    tags=["Outfits"],
)

BUCKET_NAME = "outfit-images"
MAX_IMAGES = 2
MAX_OUTFITS_PER_USER = 5
MAX_FILE_SIZE = 5 * 1024 * 1024
ALLOWED_GENDERS = {
    "women",
    "girl_kid",
    "boy_kid",
    "men",
    "unisex_adult",
    "unisex_kid",
}

KID_GENDERS = {
    "girl_kid",
    "boy_kid",
    "unisex_kid",
}

ALLOWED_TYPES = {
    "image/jpeg",
    "image/png",
    "image/webp",
}

ALLOWED_EXTENSIONS = {
    ".jpg",
    ".jpeg",
    ".png",
    ".webp",
}



def get_uploader(user_id: str):
    """Validate that the authenticated account has a User profile."""

    user = (
        supabase.table("users")
        .select("id")
        .eq("id", user_id)
        .limit(1)
        .execute()
    )

    if user.data:
        return "user"

    raise HTTPException(
        status_code=403,
        detail="User profile not found. You cannot upload outfits as a User.",
    )

ALLOWED_RENTAL_PERCENTAGES = {15, 20, 25}
ALLOWED_DEPOSIT_PERCENTAGES = {40, 45, 50}


def calculate_outfit_pricing(
    mrp: float,
    rental_percentage: int,
    security_deposit_percentage: int,
):
    if mrp <= 0:
        raise HTTPException(
            status_code=400,
            detail="MRP must be greater than zero.",
        )

    if rental_percentage not in ALLOWED_RENTAL_PERCENTAGES:
        raise HTTPException(
            status_code=400,
            detail="Invalid rental percentage. Allowed values: 15, 20, 25.",
        )

    if security_deposit_percentage not in ALLOWED_DEPOSIT_PERCENTAGES:
        raise HTTPException(
            status_code=400,
            detail="Invalid security deposit percentage. Allowed values: 40, 45, 50.",
        )

    rental_price = round(mrp * rental_percentage / 100, 2)
    security_deposit = round(mrp * security_deposit_percentage / 100, 2)

    return rental_price, security_deposit



@router.post("")
async def create_outfit(
    name: str = Form(...),
    description: str = Form(...),
    gender: str = Form(...),

    brand: str | None = Form(None),
    occasion: str = Form(...),
    category: str = Form(...),

    outfit_type: str | None = Form(None),
    fit: str | None = Form(None),
    pattern: str | None = Form(None),
    collar: str | None = Form(None),
    age_group: str | None = Form(None),

    mrp: float = Form(...),
    rental_percentage: int = Form(15),
    security_deposit_percentage: int = Form(40),

    color_name: str | None = Form(None),
    color_hex: str | None = Form(None),

    size_type: str = Form("standard"),
    sizes: str = Form("[]"),
    measurements: str = Form("{}"),

    material: str | None = Form(None),
    sleeve: str | None = Form(None),

    photos: list[UploadFile] = File(...),
    current_user=Depends(get_current_user),
):
    name = name.strip()
    gender = gender.strip().lower()

    if gender not in ALLOWED_GENDERS:
        raise HTTPException(
            status_code=400,
            detail="Invalid gender category.",
        )

    if gender in KID_GENDERS:
        if not age_group or not age_group.strip():
            raise HTTPException(
                status_code=400,
                detail="Age group is required for kids' outfits.",
            )

        if size_type != "standard":
            raise HTTPException(
                status_code=400,
                detail="Kids' outfits must use standard sizes.",
            )
    else:
        age_group = None

    if outfit_type:
        outfit_type = outfit_type.strip() or None

    if fit:
        fit = fit.strip() or None

    if pattern:
        pattern = pattern.strip() or None

    if collar:
        collar = collar.strip() or None

    if age_group:
        age_group = age_group.strip()

    if len(name) < 2:
        raise HTTPException(
            status_code=400,
            detail="Outfit name must contain at least 2 characters.",
        )

    rental_price, security_deposit = calculate_outfit_pricing(
        mrp=mrp,
        rental_percentage=rental_percentage,
        security_deposit_percentage=security_deposit_percentage,
    )

    if not photos or len(photos) > MAX_IMAGES:
        raise HTTPException(
            status_code=400,
            detail="You can upload a maximum of 2 images per outfit. Please remove extra images.",
        )

    if size_type not in {"standard", "measurements"}:
        raise HTTPException(
            status_code=400,
            detail="Invalid size type.",
        )

    try:
        parsed_sizes = json.loads(sizes)
        parsed_measurements = json.loads(measurements)
    except json.JSONDecodeError:
        raise HTTPException(
            status_code=400,
            detail="Invalid sizes or measurements JSON.",
        )

    if not isinstance(parsed_sizes, list):
        raise HTTPException(
            status_code=400,
            detail="Sizes must be a JSON array.",
        )

    if not isinstance(parsed_measurements, dict):
        raise HTTPException(
            status_code=400,
            detail="Measurements must be a JSON object.",
        )

    if size_type == "standard" and not parsed_sizes:
        raise HTTPException(
            status_code=400,
            detail="Select at least one standard size.",
        )

    if size_type == "measurements" and not parsed_measurements:
        raise HTTPException(
            status_code=400,
            detail="Provide outfit measurements.",
        )

    user_id = str(current_user.id)

    try:
        uploader_role = get_uploader(user_id)
    except HTTPException:
        raise
    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Failed to verify uploader profile.",
        )

    # Validate all files before creating database records.
    for photo in photos:
        extension = Path(photo.filename or "").suffix.lower()

        if extension not in ALLOWED_EXTENSIONS:
            raise HTTPException(
                status_code=400,
                detail=f"Unsupported image file: {photo.filename}",
            )

        if photo.content_type not in ALLOWED_TYPES:
            raise HTTPException(
                status_code=400,
                detail=f"Unsupported image type: {photo.filename}",
            )

        contents = await photo.read()

        if not contents or len(contents) > MAX_FILE_SIZE:
            raise HTTPException(
                status_code=400,
                detail="Each image must be between 1 byte and 5 MB.",
            )

        photo.file.seek(0)

    # User accounts can publish at most five outfits. Vendors are not
    # subject to this user-account limit.
    if uploader_role == "user":
        try:
            existing_user_outfits = (
                supabase.table("outfits")
                .select("id")
                .eq("uploaded_by", user_id)
                .eq("role", "user")
                .execute()
            )
            outfit_count = len(existing_user_outfits.data or [])
        except Exception as exc:
            print("USER OUTFIT LIMIT CHECK ERROR:", repr(exc))
            raise HTTPException(
                status_code=500,
                detail="Could not verify your outfit upload limit. Please try again.",
            )

        if outfit_count >= MAX_OUTFITS_PER_USER:
            raise HTTPException(
                status_code=403,
                detail=(
                    "User limitations reached. You can upload only 5 outfits. "
                    "Delete an outfit with zero trial requests and zero rental "
                    "bookings to upload another outfit."
                ),
            )

    outfit_id = str(uuid.uuid4())
    uploaded_paths = []
    outfit_created = False

    outfit_data = {
        "id": outfit_id,
        "uploaded_by": user_id,
        "role": uploader_role,
        "name": name,
        "description": description.strip(),
        "gender": gender,
        "brand": brand.strip() if brand else None,
        "occasion": occasion,
        "category": category,
        "rental_price": rental_price,
        "mrp": mrp,
        "security_deposit": security_deposit,
        "color_name": color_name,
        "color_hex": color_hex,
        "size_type": size_type,
        "sizes": parsed_sizes,
        "measurements": parsed_measurements,
        "material": material.strip() if material else None,
        "sleeve": sleeve.strip() if sleeve else None,
        "status": "published",
        "is_available": True,
        "outfit_type": outfit_type,
        "fit": fit,
        "pattern": pattern,
        "collar": collar,
        "age_group": age_group,
    }

    try:
        result = (
            supabase.table("outfits")
            .insert(outfit_data)
            .execute()
        )

        if not result.data:
            raise RuntimeError("Outfit database insert failed.")

        outfit_created = True
        image_records = []

        for index, photo in enumerate(photos):
            extension = Path(photo.filename or "").suffix.lower()
            storage_path = (
                f"{user_id}/{outfit_id}/{index + 1}{extension}"
            )

            contents = await photo.read()

            supabase.storage.from_(BUCKET_NAME).upload(
                storage_path,
                contents,
                {
                    "content-type": photo.content_type,
                    "upsert": "false",
                },
            )

            uploaded_paths.append(storage_path)

            image_url = (
                supabase.storage
                .from_(BUCKET_NAME)
                .get_public_url(storage_path)
            )

            image_records.append({
                "outfit_id": outfit_id,
                "image_url": image_url,
                "storage_path": storage_path,
                "display_order": index,
                "is_cover": index == 0,
            })

        image_result = (
            supabase.table("outfit_images")
            .insert(image_records)
            .execute()
        )

        if not image_result.data:
            raise RuntimeError("Failed to save outfit images.")

        return {
            "success": True,
            "message": "Outfit published successfully.",
            "outfit_id": outfit_id,
            "uploaded_by": user_id,
            "role": uploader_role,
            "images": image_result.data,
        }

    except Exception as exc:
        # Best-effort cleanup of files if any stage fails.
        if uploaded_paths:
            try:
                supabase.storage.from_(BUCKET_NAME).remove(
                    uploaded_paths
                )
            except Exception as cleanup_error:
                print("STORAGE CLEANUP ERROR:", repr(cleanup_error))

        if outfit_created:
            try:
                supabase.table("outfits").delete().eq(
                    "id", outfit_id
                ).execute()
            except Exception as cleanup_error:
                print("OUTFIT CLEANUP ERROR:", repr(cleanup_error))

        print("CREATE OUTFIT ERROR:", repr(exc))

        raise HTTPException(
            status_code=500,
            detail="Failed to publish outfit. Please try again.",
        )


@router.get("")
async def get_my_outfits(current_user=Depends(get_current_user)):
    """Return outfits uploaded by the authenticated vendor, with their images."""
    user_id = str(current_user.id)

    try:
        result = (
            supabase.table("outfits")
            .select("*")
            .eq("uploaded_by", user_id)
            .eq("role", "vendor")
            .order("created_at", desc=True)
            .execute()
        )
        outfits = result.data or []

        if not outfits:
            return {"success": True, "count": 0, "outfits": []}

        outfit_ids = [item["id"] for item in outfits if item.get("id")]
        image_result = (
            supabase.table("outfit_images")
            .select("outfit_id,image_url,storage_path,display_order,is_cover")
            .in_("outfit_id", outfit_ids)
            .order("display_order")
            .execute()
        )
        images_by_outfit = {}
        for image in (image_result.data or []):
            images_by_outfit.setdefault(image.get("outfit_id"), []).append(image)

        for outfit in outfits:
            images = images_by_outfit.get(outfit.get("id"), [])
            outfit["images"] = images
            cover = next((img for img in images if img.get("is_cover")), None)
            if cover is None and images:
                cover = images[0]
            outfit["cover_image_url"] = cover.get("image_url") if cover else None

        return {"success": True, "count": len(outfits), "outfits": outfits}

    except Exception as exc:
        print("GET MY OUTFITS ERROR:", repr(exc))
        raise HTTPException(
            status_code=500,
            detail="Failed to load your outfits. Please try again.",
        )


@router.get("/{outfit_id}")
def get_outfit_details(outfit_id: str, current_user=Depends(get_current_user)):
    """Return one outfit and its ordered images, only to its uploader."""
    user_id = str(current_user.id)
    try:
        result = (supabase.table("outfits").select("*")
                  .eq("id", outfit_id).eq("uploaded_by", user_id).limit(1).execute())
        if not result.data:
            raise HTTPException(status_code=404, detail="Outfit not found.")
        outfit = result.data[0]
        image_result = (supabase.table("outfit_images")
                        .select("id,outfit_id,image_url,storage_path,display_order,is_cover,created_at")
                        .eq("outfit_id", outfit_id).order("display_order").execute())
        images = image_result.data or []
        images.sort(key=lambda image: (not image.get("is_cover", False), image.get("display_order", 0)))
        outfit["images"] = images
        cover = next((image for image in images if image.get("is_cover")), images[0] if images else None)
        outfit["cover_image_url"] = cover.get("image_url") if cover else None
        return {"success": True, "outfit": outfit}
    except HTTPException:
        raise
    except Exception as exc:
        print("GET OUTFIT DETAILS ERROR:", repr(exc))
        raise HTTPException(status_code=500, detail="Failed to load outfit details.")


@router.patch("/{outfit_id}/availability")
def update_outfit_availability(outfit_id: str, payload: dict, current_user=Depends(get_current_user)):
    """Update availability only for an outfit owned by the authenticated user."""
    if not isinstance(payload.get("is_available"), bool):
        raise HTTPException(status_code=400, detail="is_available must be true or false.")
    user_id = str(current_user.id)
    try:
        existing = (supabase.table("outfits").select("id")
                    .eq("id", outfit_id).eq("uploaded_by", user_id).limit(1).execute())
        if not existing.data:
            raise HTTPException(status_code=404, detail="Outfit not found.")
        updated = (supabase.table("outfits").update({"is_available": payload["is_available"]})
                   .eq("id", outfit_id).eq("uploaded_by", user_id)
                   .execute())
        if not updated.data:
            raise HTTPException(status_code=500, detail="Availability could not be updated.")
        return {"success": True, "is_available": payload["is_available"]}
    except HTTPException:
        raise
    except Exception as exc:
        print("UPDATE OUTFIT AVAILABILITY ERROR:", repr(exc))
        raise HTTPException(status_code=500, detail="Failed to update outfit availability.")


@router.patch("/{outfit_id}")
async def update_outfit(
    outfit_id: str,
    name: str = Form(...),
    description: str = Form(...),
    gender: str = Form(...),
    brand: str | None = Form(None),
    occasion: str = Form(...),
    category: str = Form(...),
    mrp: float = Form(...),
    rental_percentage: int = Form(15),
    security_deposit_percentage: int = Form(40),
        color_name: str | None = Form(None),
    color_hex: str | None = Form(None),

    outfit_type: str | None = Form(None),
    fit: str | None = Form(None),
    pattern: str | None = Form(None),
    collar: str | None = Form(None),
    age_group: str | None = Form(None),

    size_type: str = Form("standard"),
    sizes: str = Form("[]"),
    measurements: str = Form("{}"),

    material: str | None = Form(None),
    sleeve: str | None = Form(None),

    keep_image_ids: str = Form("[]"),
    photos: list[UploadFile] | None = File(None),
    current_user=Depends(get_current_user),

):


    user_id = str(current_user.id)
    gender = gender.strip().lower()

    if gender not in ALLOWED_GENDERS:
        raise HTTPException(
            status_code=400,
            detail="Invalid gender category.",
        )

    if gender in KID_GENDERS:
        if not age_group or not age_group.strip():
            raise HTTPException(
                status_code=400,
                detail="Age group is required for kids' outfits.",
            )

        if size_type != "standard":
            raise HTTPException(
                status_code=400,
                detail="Kids' outfits must use standard sizes.",
            )
    else:
        age_group = None

    outfit_type = outfit_type.strip() if outfit_type else None
    fit = fit.strip() if fit else None
    pattern = pattern.strip() if pattern else None
    collar = collar.strip() if collar else None
    age_group = age_group.strip() if age_group else None

    # Verify ownership
    existing = (
        supabase.table("outfits")
        .select("id")
        .eq("id", outfit_id)
        .eq("uploaded_by", user_id)
        .limit(1)
        .execute()
    )

    if not existing.data:
        raise HTTPException(status_code=404, detail="Outfit not found.")

    if len(name.strip()) < 2:
        raise HTTPException(status_code=400, detail="Outfit name must contain at least 2 characters.")

    rental_price, security_deposit = calculate_outfit_pricing(
        mrp=mrp,
        rental_percentage=rental_percentage,
        security_deposit_percentage=security_deposit_percentage,
    )

    if size_type not in {"standard", "measurements"}:
        raise HTTPException(status_code=400, detail="Invalid size type.")

    try:
        parsed_sizes = json.loads(sizes)
        parsed_measurements = json.loads(measurements)
        retained_ids = json.loads(keep_image_ids)
    except json.JSONDecodeError:
        raise HTTPException(status_code=400, detail="Invalid image, size or measurement data.")

    if not isinstance(parsed_sizes, list) or not isinstance(parsed_measurements, dict):
        raise HTTPException(status_code=400, detail="Invalid sizes or measurements.")

    if not isinstance(retained_ids, list) or not all(
        isinstance(image_id, str) for image_id in retained_ids
    ):
        raise HTTPException(status_code=400, detail="Invalid retained image IDs.")

    if size_type == "standard" and not parsed_sizes:
        raise HTTPException(status_code=400, detail="Select at least one standard size.")

    if size_type == "measurements" and not parsed_measurements:
        raise HTTPException(status_code=400, detail="Provide outfit measurements.")

    # Fetch existing images
    image_result = (
        supabase.table("outfit_images")
        .select("id,storage_path")
        .eq("outfit_id", outfit_id)
        .execute()
    )

    existing_images = image_result.data or []
    existing_ids = {str(img["id"]) for img in existing_images}

    if not set(retained_ids).issubset(existing_ids):
        raise HTTPException(status_code=400, detail="Invalid image selection.")

    new_photos = photos or []

    if len(retained_ids) + len(new_photos) < 1:
        raise HTTPException(status_code=400, detail="At least one outfit image is required.")

    if len(retained_ids) + len(new_photos) > MAX_IMAGES:
        raise HTTPException(status_code=400, detail="You can upload a maximum of 2 images per outfit.")

    # Validate new images
    validated_photos = []

    for photo in new_photos:
        extension = Path(photo.filename or "").suffix.lower()

        if extension not in ALLOWED_EXTENSIONS or photo.content_type not in ALLOWED_TYPES:
            raise HTTPException(status_code=400, detail="Unsupported image format.")

        contents = await photo.read()

        if not contents or len(contents) > MAX_FILE_SIZE:
            raise HTTPException(status_code=400, detail="Each image must be between 1 byte and 5 MB.")

        photo.file.seek(0)
        validated_photos.append(photo)

    uploaded_paths = []
    inserted_image_ids = []

    try:
        # Update outfit information
        update_data = {
            "name": name.strip(),
            "description": description.strip(),
            "gender": gender,
            "brand": brand.strip() if brand else None,
            "outfit_type": outfit_type,
            "fit": fit,
            "pattern": pattern,
            "collar": collar,
            "age_group": age_group,
            "occasion": occasion,
            "category": category,
            "rental_price": rental_price,
            "mrp": mrp,
            "security_deposit": security_deposit,
            "color_name": color_name,
            "color_hex": color_hex,
            "size_type": size_type,
            "sizes": parsed_sizes,
            "measurements": parsed_measurements,
            "material": material.strip() if material else None,
            "sleeve": sleeve.strip() if sleeve else None,
        }

        updated = (
            supabase.table("outfits")
            .update(update_data)
            .eq("id", outfit_id)
            .eq("uploaded_by", user_id)
            .execute()
        )

        if not updated.data:
            raise RuntimeError("Outfit update failed.")

        # Remove images not retained
        removed_images = [
            img for img in existing_images
            if str(img["id"]) not in retained_ids
        ]

        # Upload new images
        next_order = 0
        new_records = []

        for index, photo in enumerate(validated_photos):
            extension = Path(photo.filename or "").suffix.lower()
            storage_path = (
                f"{user_id}/{outfit_id}/{uuid.uuid4()}{extension}"
            )

            contents = await photo.read()

            supabase.storage.from_(BUCKET_NAME).upload(
                storage_path,
                contents,
                {
                    "content-type": photo.content_type,
                    "upsert": "false",
                },
            )

            uploaded_paths.append(storage_path)

            image_url = supabase.storage.from_(BUCKET_NAME).get_public_url(storage_path)

            new_records.append({
                "outfit_id": outfit_id,
                "image_url": image_url,
                "storage_path": storage_path,
                "display_order": len(retained_ids) + index,
                "is_cover": len(retained_ids) == 0 and index == 0,
            })

        if new_records:
            inserted = (
                supabase.table("outfit_images")
                .insert(new_records)
                .execute()
            )

            if not inserted.data:
                raise RuntimeError("Failed to save new images.")

            inserted_image_ids = [img["id"] for img in inserted.data]

        # Delete removed image records and storage files
        removed_ids = [img["id"] for img in removed_images]
        removed_paths = [
            img["storage_path"] for img in removed_images
            if img.get("storage_path")
        ]

        if removed_ids:
            supabase.table("outfit_images").delete().in_(
                "id", removed_ids
            ).eq("outfit_id", outfit_id).execute()

        if removed_paths:
            supabase.storage.from_(BUCKET_NAME).remove(removed_paths)

        # Reorder retained and new images
        final_images = (
            supabase.table("outfit_images")
            .select("id")
            .eq("outfit_id", outfit_id)
            .execute()
        )

        final_ids = [img["id"] for img in final_images.data or []]

        for index, image_id in enumerate(final_ids):
            supabase.table("outfit_images").update({
                "display_order": index,
                "is_cover": index == 0,
            }).eq("id", image_id).eq("outfit_id", outfit_id).execute()

        return {
            "success": True,
            "message": "Outfit updated successfully.",
            "outfit_id": outfit_id,
        }

    except HTTPException:
        raise

    except Exception as exc:
        print("UPDATE OUTFIT ERROR:", repr(exc))

        # Clean up newly uploaded files if the operation fails
        if uploaded_paths:
            try:
                supabase.storage.from_(BUCKET_NAME).remove(uploaded_paths)
            except Exception as cleanup_error:
                print("UPDATE CLEANUP ERROR:", repr(cleanup_error))

        if inserted_image_ids:
            try:
                supabase.table("outfit_images").delete().in_(
                    "id", inserted_image_ids
                ).execute()
            except Exception as cleanup_error:
                print("IMAGE RECORD CLEANUP ERROR:", repr(cleanup_error))

        raise HTTPException(
            status_code=500,
            detail="Failed to update outfit. Please try again.",
        )
