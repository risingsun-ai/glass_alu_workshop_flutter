import 'package:flutter/widgets.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';

/// Tokenized feedback keys emitted by Cubits/Blocs so that user-facing
/// snackbar messages are resolved through [AppLocalizations] in the UI layer.
abstract final class AppFeedback {
  static const String prefix = '@l10n:';

  static const String poApproved = '${prefix}fbPoApproved';
  static const String poCancelled = '${prefix}fbPoCancelled';
  static String supplierInvoiceLogged(String invoiceNumber) =>
      '${prefix}fbSupplierInvoiceLogged:$invoiceNumber';
  static const String supplierInvoiceVoided =
      '${prefix}fbSupplierInvoiceVoided';
  static const String supplierInvoiceApproved =
      '${prefix}fbSupplierInvoiceApproved';
  static const String supplierInvoiceSettled =
      '${prefix}fbSupplierInvoiceSettled';
  static String supplierRegistered(String name) =>
      '${prefix}fbSupplierRegistered:$name';
  static const String supplierUpdated = '${prefix}fbSupplierUpdated';
  static const String supplierDeactivated = '${prefix}fbSupplierDeactivated';
  static const String salesConfigSaved = '${prefix}fbSalesConfigSaved';
  static const String salesConfigDeleted = '${prefix}fbSalesConfigDeleted';
  static const String pricingRuleCreated = '${prefix}fbPricingRuleCreated';
  static const String pricingRuleUpdated = '${prefix}fbPricingRuleUpdated';
  static const String pricingRuleDeleted = '${prefix}fbPricingRuleDeleted';
  static const String userLocked = '${prefix}fbUserLocked';
  static const String userUnlocked = '${prefix}fbUserUnlocked';
  static const String userRbacUpdated = '${prefix}fbUserRbacUpdated';
  static const String userDeactivated = '${prefix}fbUserDeactivated';
  static String rolePermissionsUpdated(String role) =>
      '${prefix}fbRolePermissionsUpdated:$role';
  static String materialRegistered(String code) =>
      '${prefix}fbMaterialRegistered:$code';
  static const String materialUpdated = '${prefix}fbMaterialUpdated';
  static const String materialRemoved = '${prefix}fbMaterialRemoved';
  static String branchCreated(String code) => '${prefix}fbBranchCreated:$code';
  static const String branchUpdated = '${prefix}fbBranchUpdated';
  static const String branchDeactivated = '${prefix}fbBranchDeactivated';
  static const String parThresholdSaved = '${prefix}fbParThresholdSaved';
  static const String reorderRuleDeleted = '${prefix}fbReorderRuleDeleted';

  /// Resolves a tokenized `@l10n:...` message using [AppLocalizations], or
  /// returns [raw] unchanged when it is already a localized/server message.
  static String resolve(BuildContext context, String raw) {
    if (!raw.startsWith(prefix)) return raw;
    final l10n = AppLocalizations.of(context);
    final payload = raw.substring(prefix.length);
    final colonIdx = payload.indexOf(':');
    final key = colonIdx == -1 ? payload : payload.substring(0, colonIdx);
    final arg = colonIdx == -1 ? '' : payload.substring(colonIdx + 1);

    return switch (key) {
      'fbPoApproved' => l10n.fbPoApproved,
      'fbPoCancelled' => l10n.fbPoCancelled,
      'fbSupplierInvoiceLogged' => l10n.fbSupplierInvoiceLogged(arg),
      'fbSupplierInvoiceVoided' => l10n.fbSupplierInvoiceVoided,
      'fbSupplierInvoiceApproved' => l10n.fbSupplierInvoiceApproved,
      'fbSupplierInvoiceSettled' => l10n.fbSupplierInvoiceSettled,
      'fbSupplierRegistered' => l10n.fbSupplierRegistered(arg),
      'fbSupplierUpdated' => l10n.fbSupplierUpdated,
      'fbSupplierDeactivated' => l10n.fbSupplierDeactivated,
      'fbSalesConfigSaved' => l10n.fbSalesConfigSaved,
      'fbSalesConfigDeleted' => l10n.fbSalesConfigDeleted,
      'fbPricingRuleCreated' => l10n.fbPricingRuleCreated,
      'fbPricingRuleUpdated' => l10n.fbPricingRuleUpdated,
      'fbPricingRuleDeleted' => l10n.fbPricingRuleDeleted,
      'fbUserLocked' => l10n.fbUserLocked,
      'fbUserUnlocked' => l10n.fbUserUnlocked,
      'fbUserRbacUpdated' => l10n.fbUserRbacUpdated,
      'fbUserDeactivated' => l10n.fbUserDeactivated,
      'fbRolePermissionsUpdated' => l10n.fbRolePermissionsUpdated(arg),
      'fbMaterialRegistered' => l10n.fbMaterialRegistered(arg),
      'fbMaterialUpdated' => l10n.fbMaterialUpdated,
      'fbMaterialRemoved' => l10n.fbMaterialRemoved,
      'fbBranchCreated' => l10n.fbBranchCreated(arg),
      'fbBranchUpdated' => l10n.fbBranchUpdated,
      'fbBranchDeactivated' => l10n.fbBranchDeactivated,
      'fbParThresholdSaved' => l10n.fbParThresholdSaved,
      'fbReorderRuleDeleted' => l10n.fbReorderRuleDeleted,
      _ => raw,
    };
  }
}
