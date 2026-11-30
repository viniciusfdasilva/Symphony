#include "../Patterns.h"
#include "../Utils/PatternUtils.h"

#include "Aud/IR/AudDialect.h"
#include "Aud/IR/AudOps.h"
#include "Aud/IR/AudTypes.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Math/IR/Math.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Transforms/DialectConversion.h"

#include <algorithm>
#include <cmath>

using namespace mlir;
using namespace mlir::aud;

namespace {

struct CastLowering : OpConversionPattern<UnrealizedConversionCastOp> {
  using OpConversionPattern::OpConversionPattern;

  LogicalResult
  matchAndRewrite(UnrealizedConversionCastOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rw) const override {
    if (adaptor.getOperands().size() != 1 || op->getNumResults() != 1)
      return failure();
    Value in = adaptor.getOperands()[0];
    if (in.getType() != op.getResult(0).getType())
      return failure();
    rw.replaceOp(op, in);
    return success();
  }
};

} // namespace

void mlir::aud::populateAudCastPatterns(const TypeConverter &tc,
                                        RewritePatternSet &patterns) {
  patterns.add<CastLowering>(tc, patterns.getContext());
}