#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/IR/Builders.h"
#include "mlir/IR/BuiltinTypeInterfaces.h"
#include "mlir/IR/DialectImplementation.h"
#include "llvm/ADT/TypeSwitch.h"

using namespace mlir;
using namespace mlir::aud;

#include "Aud/IR/AudOpsDialect.cpp.inc"

// Parser/printer do comprimento: inteiro >= 0, ou `?` (dinâmico).
// Usados por custom<SigLength>($length) em AudTypes.td.
static ParseResult parseSigLength(AsmParser &p, int64_t &len) {
  if (succeeded(p.parseOptionalQuestion())) {
    len = ShapedType::kDynamic;
    return success();
  }
  return p.parseInteger(len);
}

static void printSigLength(AsmPrinter &p, int64_t len) {
  if (ShapedType::isDynamic(len))
    p << "?";
  else
    p << len;
}

// Types: !aud.sig
#define GET_TYPEDEF_CLASSES
#include "Aud/IR/AudTypes.cpp.inc"

// Attributes: #aud.wave<...>
// (definições do attr + parseAttribute/printAttribute do dialeto)
#define GET_ATTRDEF_CLASSES
#include "Aud/IR/AudAttrDefs.cpp.inc"

LogicalResult SigType::verify(function_ref<InFlightDiagnostic()> emitError,
                              Type elementType, int64_t length) {
  if (!isa<FloatType>(elementType))
    return emitError() << "element type must be a float type, got " << elementType;
  if (!ShapedType::isDynamic(length) && length <= 0)
    return emitError() << "length must be positive or '?', got " << length;
  return success();
}

void AudDialect::initialize() {
  addTypes<
#define GET_TYPEDEF_LIST
#include "Aud/IR/AudTypes.cpp.inc"
      >();
  addAttributes<
#define GET_ATTRDEF_LIST
#include "Aud/IR/AudAttrDefs.cpp.inc"
      >();
  addOperations<
#define GET_OP_LIST
#include "Aud/IR/AudOps.cpp.inc"
      >();
}