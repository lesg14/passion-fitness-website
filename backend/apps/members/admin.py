from django import forms
from django.contrib import admin
from django.db import transaction

from .models import Member, MemberDocumentChange
from .validators import validate_birth_date, validate_document_number, validate_ten_digits


class MemberAdminForm(forms.ModelForm):
    numero_documento = forms.CharField(max_length=20, strip=False, validators=[validate_document_number])
    telefono = forms.CharField(max_length=20, required=False, strip=False, validators=[validate_ten_digits])
    fecha_nacimiento = forms.DateField(required=False, validators=[validate_birth_date])

    class Meta:
        model = Member
        fields = "__all__"


class MemberDocumentChangeInline(admin.TabularInline):
    model = MemberDocumentChange
    fields = (
        "tipo_documento_anterior",
        "numero_documento_anterior",
        "tipo_documento_nuevo",
        "numero_documento_nuevo",
        "modificado_por",
        "modificado_en",
    )
    readonly_fields = fields
    extra = 0
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(Member)
class MemberAdmin(admin.ModelAdmin):
    form = MemberAdminForm
    inlines = (MemberDocumentChangeInline,)
    list_display = ("__str__", "tipo_documento", "numero_documento", "telefono", "user", "esta_activo", "archivado")
    search_fields = ("nombres", "apellidos", "numero_documento", "telefono", "email")
    list_filter = ("tipo_documento", "archivado")
    actions = ("archivar_miembros", "restaurar_miembros")

    @admin.action(description="Archivar miembros seleccionados")
    @transaction.atomic
    def archivar_miembros(self, request, queryset):
        for member in queryset.select_for_update():
            member.archivado = True
            member.save(update_fields=["archivado"])

    @admin.action(description="Restaurar miembros seleccionados")
    def restaurar_miembros(self, request, queryset):
        queryset.update(archivado=False)

    def has_delete_permission(self, request, obj=None):
        return False

    @transaction.atomic
    def save_model(self, request, obj, form, change):
        previous = None
        if change:
            previous = Member.objects.select_for_update().get(pk=obj.pk)
        super().save_model(request, obj, form, change)
        if previous and (
            previous.tipo_documento != obj.tipo_documento
            or previous.numero_documento != obj.numero_documento
        ):
            MemberDocumentChange.objects.create(
                member=obj,
                tipo_documento_anterior=previous.tipo_documento,
                numero_documento_anterior=previous.numero_documento,
                tipo_documento_nuevo=obj.tipo_documento,
                numero_documento_nuevo=obj.numero_documento,
                modificado_por=request.user,
            )

    @admin.display(boolean=True, description="Activo")
    def esta_activo(self, obj):
        return obj.esta_activo
