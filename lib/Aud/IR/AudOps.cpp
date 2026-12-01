#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudTypes.h"

#define GET_OP_CLASSES
#include "Aud/IR/AudOps.cpp.inc"
#include "Aud/IR/AudEnum.cpp.inc"


using namespace mlir;
using namespace mlir::aud;


LogicalResult DivOp::verify()
{
    if(this->getFactor().convertToDouble() == 0.0) return emitOpError("Invalid operation: Division by zero");
    return success();
}

// avg/min/max/clamp/transpose combinam osciladores: os operandos precisam
// vir de aud.osc (o lowering lê frequência e forma de onda da op de origem).
static LogicalResult requireOsc(Operation *op, Value v, StringRef what)
{
    if (!v.getDefiningOp<OscOp>())
        return op->emitOpError() << what << " must be produced by aud.osc";
    return success();
}

LogicalResult TransposeOp::verify()
{
    return requireOsc(getOperation(), getInput(), "operand");
}

LogicalResult AvgOp::verify()
{
    if (failed(requireOsc(getOperation(), getLhs(), "lhs"))) return failure();
    return requireOsc(getOperation(), getRhs(), "rhs");
}

LogicalResult MinOp::verify()
{
    if (failed(requireOsc(getOperation(), getLhs(), "lhs"))) return failure();
    return requireOsc(getOperation(), getRhs(), "rhs");
}

LogicalResult MaxOp::verify()
{
    if (failed(requireOsc(getOperation(), getLhs(), "lhs"))) return failure();
    return requireOsc(getOperation(), getRhs(), "rhs");
}

LogicalResult ClampOp::verify()
{
    if (getMax().convertToDouble() < getMin().convertToDouble())
        return emitOpError("max must be >= min");
    return requireOsc(getOperation(), getInput(), "operand");
}

LogicalResult ReverbOp::verify() {
  if (getDelayAttr().getValueAsDouble() <= 0.0)
    return emitOpError("delay must be positive");
  double d = getDecayAttr().getValueAsDouble();
  if (d < 0.0 || d >= 1.0)
    return emitOpError("decay must be in [0, 1) for the feedback to be stable");
  return success();
}

LogicalResult OscOp::verify() {
  if (getFreq().convertToDouble() <= 0.0)
    return emitOpError("frequency must be positive");
  double duty = getDutyAttr().getValueAsDouble();
  if (duty <= 0.0 || duty >= 1.0)
    return emitOpError("duty must be in (0, 1)");
  if (!cast<SigType>(getType()).hasStaticLength())
    return emitOpError("result type must have a static length (e.g. !aud.sig<f32, 4800>)");
  return success();
}

LogicalResult EnvOp::verify() {
  if (getAttack().convertToDouble() < 0.0)
    return emitOpError("attack must be non-negative");
  if (getRelease().convertToDouble() < 0.0)
    return emitOpError("release must be non-negative");
  return success();
}

LogicalResult SilenceOp::verify() {
  if (!cast<SigType>(getType()).hasStaticLength())
    return emitOpError("result type must have a static length (e.g. !aud.sig<f32, 4800>)");
  return success();
}

LogicalResult ConcatOp::verify() {
  if (getInputs().empty())
    return emitOpError("expects at least one operand");

  auto outTy = cast<SigType>(getType());
  int64_t sum = 0;
  bool anyDynamic = false;

  for (Value v : getInputs()) {
    auto t = cast<SigType>(v.getType());
    if (t.getElementType() != outTy.getElementType())
      return emitOpError("operands and result must have the same element type");
    if (t.hasStaticLength())
      sum += t.getLength();
    else
      anyDynamic = true;
  }

  if (anyDynamic) {
    if (outTy.hasStaticLength())
      return emitOpError("result length must be '?' when an operand has dynamic length");
  } else if (!outTy.hasStaticLength() || outTy.getLength() != sum) {
    return emitOpError() << "result length must be " << sum
                         << " (the sum of the operand lengths)";
  }
  return success();
}