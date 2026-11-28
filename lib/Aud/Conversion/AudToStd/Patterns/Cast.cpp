#include "../Patterns.h"

#include "mlir/IR/BuiltinOps.h"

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