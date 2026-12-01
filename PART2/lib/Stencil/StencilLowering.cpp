#include "Stencil/StencilDialect.h"
#include "Stencil/StencilOps.h"

#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/ControlFlow/IR/ControlFlow.h"
#include "mlir/Dialect/ControlFlow/IR/ControlFlowOps.h"
#include "mlir/Dialect/Linalg/IR/Linalg.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/IR/PatternMatch.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

#include "llvm/ADT/SmallVector.h"

#include <algorithm>
#include <memory>

using namespace mlir;
using namespace mlir::stencil;

namespace {

// ============================================================
// stencil.apply -> linalg.generic
// ============================================================

class ApplyOpLowering : public OpRewritePattern<ApplyOp> {
public:
  using OpRewritePattern<ApplyOp>::OpRewritePattern;

  LogicalResult matchAndRewrite(
      ApplyOp op,
      PatternRewriter &rewriter) const override {

    Location loc = op.getLoc();

    Value input = op.getInput();
    Value output = op.getOutput();
    ArrayAttr offsets = op.getOffsets();
    llvm::APFloat scale = op.getScale();

    auto inputType = dyn_cast<MemRefType>(input.getType());
    auto outputType = dyn_cast<MemRefType>(output.getType());

    if (!inputType || !outputType ||
        inputType.getRank() != 2 ||
        outputType.getRank() != 2 ||
        inputType.getElementType() != rewriter.getF64Type() ||
        outputType.getElementType() != rewriter.getF64Type()) {
      return rewriter.notifyMatchFailure(
          op, "expected two-dimensional memrefs of f64");
    }

    for (int64_t i = 0; i < 2; ++i) {
      int64_t inputSize = inputType.getDimSize(i);
      int64_t outputSize = outputType.getDimSize(i);

      if (!ShapedType::isDynamic(inputSize) &&
          !ShapedType::isDynamic(outputSize) &&
          inputSize != outputSize) {
        return rewriter.notifyMatchFailure(
            op, "input and output must have compatible dimensions");
      }
    }

    if (offsets.empty()) {
      return rewriter.notifyMatchFailure(
          op, "stencil must contain at least one offset");
    }

    int64_t min0 = 0, max0 = 0;
    int64_t min1 = 0, max1 = 0;

    for (Attribute attr : offsets) {
      auto pair = dyn_cast<ArrayAttr>(attr);

      if (!pair || pair.size() != 2) {
        return rewriter.notifyMatchFailure(
            op, "expected two-dimensional offsets");
      }

      auto first = dyn_cast<IntegerAttr>(pair[0]);
      auto second = dyn_cast<IntegerAttr>(pair[1]);

      if (!first || !second) {
        return rewriter.notifyMatchFailure(
            op, "offset components must be integers");
      }

      min0 = std::min(min0, first.getInt());
      max0 = std::max(max0, first.getInt());
      min1 = std::min(min1, second.getInt());
      max1 = std::max(max1, second.getInt());
    }

    int64_t lower0 = std::max<int64_t>(0, -min0);
    int64_t upper0 = std::max<int64_t>(0, max0);
    int64_t lower1 = std::max<int64_t>(0, -min1);
    int64_t upper1 = std::max<int64_t>(0, max1);

    Value dim0 = memref::DimOp::create(rewriter, loc, output, 0);
    Value dim1 = memref::DimOp::create(rewriter, loc, output, 1);

    Value inputDim0 = memref::DimOp::create(rewriter, loc, input, 0);
    Value inputDim1 = memref::DimOp::create(rewriter, loc, input, 1);

    Value sameDim0 = arith::CmpIOp::create(
        rewriter, loc, arith::CmpIPredicate::eq, dim0, inputDim0);

    Value sameDim1 = arith::CmpIOp::create(
        rewriter, loc, arith::CmpIPredicate::eq, dim1, inputDim1);

    Value sameDimensions = arith::AndIOp::create(
        rewriter, loc, sameDim0, sameDim1);

    cf::AssertOp::create(
        rewriter, loc, sameDimensions,
        "stencil.apply: input and output dimensions must match");

    // Preserve all boundary values.

    Value zero = arith::ConstantIndexOp::create(rewriter, loc, 0);

    Value border0 = arith::ConstantIndexOp::create(
        rewriter, loc, lower0 + upper0);

    Value border1 = arith::ConstantIndexOp::create(
        rewriter, loc, lower1 + upper1);

    Value size0 = arith::SubIOp::create(
        rewriter, loc, dim0, border0);

    Value size1 = arith::SubIOp::create(
        rewriter, loc, dim1, border1);

    Value valid0 = arith::CmpIOp::create(
        rewriter, loc, arith::CmpIPredicate::sgt, size0, zero);

    Value valid1 = arith::CmpIOp::create(
        rewriter, loc, arith::CmpIPredicate::sgt, size1, zero);

    Value hasInterior = arith::AndIOp::create(
        rewriter, loc, valid0, valid1);

    scf::IfOp ifOp = scf::IfOp::create(
        rewriter, loc, hasInterior, false);

    {
      OpBuilder::InsertionGuard guard(rewriter);
      rewriter.setInsertionPointToStart(
          &ifOp.getThenRegion().front());

      SmallVector<OpFoldResult> outputOffsets = {
          rewriter.getIndexAttr(lower0),
          rewriter.getIndexAttr(lower1)
      };

      SmallVector<OpFoldResult> subviewSizes = {size0, size1};

      SmallVector<OpFoldResult> strides = {
          rewriter.getIndexAttr(1),
          rewriter.getIndexAttr(1)
      };

      Value outputInterior = memref::SubViewOp::create(
          rewriter, loc, output,
          outputOffsets, subviewSizes, strides);

      SmallVector<Value> inputSubviews;

      for (Attribute attr : offsets) {
        auto pair = cast<ArrayAttr>(attr);

        int64_t offset0 =
            cast<IntegerAttr>(pair[0]).getInt();

        int64_t offset1 =
            cast<IntegerAttr>(pair[1]).getInt();

        SmallVector<OpFoldResult> inputOffsets = {
            rewriter.getIndexAttr(lower0 + offset0),
            rewriter.getIndexAttr(lower1 + offset1)
        };

        Value inputSubview = memref::SubViewOp::create(
            rewriter, loc, input,
            inputOffsets, subviewSizes, strides);

        inputSubviews.push_back(inputSubview);
      }

      AffineMap identity =
          AffineMap::getMultiDimIdentityMap(2, rewriter.getContext());

      SmallVector<AffineMap> indexingMaps(
          inputSubviews.size() + 1, identity);

      SmallVector<utils::IteratorType> iteratorTypes(
          2, utils::IteratorType::parallel);

      linalg::GenericOp::create(
          rewriter,
          loc,
          TypeRange{},
          inputSubviews,
          ValueRange{outputInterior},
          indexingMaps,
          iteratorTypes,
          [&](OpBuilder &builder,
              Location nestedLoc,
              ValueRange args) {

            Value sum = args[0];

            for (size_t i = 1; i < inputSubviews.size(); ++i) {
              sum = arith::AddFOp::create(
                  builder, nestedLoc, sum, args[i]);
            }

            Value scaleValue = arith::ConstantOp::create(
                builder,
                nestedLoc,
                FloatAttr::get(builder.getF64Type(), scale));

            Value result = arith::MulFOp::create(
                builder, nestedLoc, sum, scaleValue);

            linalg::YieldOp::create(
                builder, nestedLoc, result);
          });
    }

    rewriter.eraseOp(op);
    return success();
  }
};


// ============================================================
// stencil.sweep -> nested scf.for
// ============================================================

class SweepOpLowering : public OpRewritePattern<SweepOp> {
public:
  using OpRewritePattern<SweepOp>::OpRewritePattern;

  LogicalResult matchAndRewrite(
      SweepOp op,
      PatternRewriter &rewriter) const override {

    Location loc = op.getLoc();

    Value input = op.getInput();
    ArrayAttr offsets = op.getOffsets();
    llvm::APFloat divisor = op.getDivisor();

    auto inputType = dyn_cast<MemRefType>(input.getType());

    if (!inputType ||
        inputType.getRank() != 2 ||
        inputType.getElementType() != rewriter.getF64Type()) {
      return rewriter.notifyMatchFailure(
          op, "expected a two-dimensional memref of f64");
    }

    if (offsets.empty()) {
      return rewriter.notifyMatchFailure(
          op, "stencil must contain at least one offset");
    }

    if (divisor.isZero()) {
      return rewriter.notifyMatchFailure(
          op, "divisor must be non-zero");
    }

    int64_t min0 = 0, max0 = 0;
    int64_t min1 = 0, max1 = 0;

    for (Attribute attr : offsets) {
      auto pair = dyn_cast<ArrayAttr>(attr);

      if (!pair || pair.size() != 2) {
        return rewriter.notifyMatchFailure(
            op, "expected two-dimensional offsets");
      }

      auto first = dyn_cast<IntegerAttr>(pair[0]);
      auto second = dyn_cast<IntegerAttr>(pair[1]);

      if (!first || !second) {
        return rewriter.notifyMatchFailure(
            op, "offset components must be integers");
      }

      min0 = std::min(min0, first.getInt());
      max0 = std::max(max0, first.getInt());
      min1 = std::min(min1, second.getInt());
      max1 = std::max(max1, second.getInt());
    }

    int64_t lower0 = std::max<int64_t>(0, -min0);
    int64_t upper0 = std::max<int64_t>(0, max0);
    int64_t lower1 = std::max<int64_t>(0, -min1);
    int64_t upper1 = std::max<int64_t>(0, max1);

    Value dim0 = memref::DimOp::create(rewriter, loc, input, 0);
    Value dim1 = memref::DimOp::create(rewriter, loc, input, 1);

    Value lowerBound0 = arith::ConstantIndexOp::create(
        rewriter, loc, lower0);

    Value lowerBound1 = arith::ConstantIndexOp::create(
        rewriter, loc, lower1);

    Value upperMargin0 = arith::ConstantIndexOp::create(
        rewriter, loc, upper0);

    Value upperMargin1 = arith::ConstantIndexOp::create(
        rewriter, loc, upper1);

    Value upperBound0 = arith::SubIOp::create(
        rewriter, loc, dim0, upperMargin0);

    Value upperBound1 = arith::SubIOp::create(
        rewriter, loc, dim1, upperMargin1);

    Value step = arith::ConstantIndexOp::create(
        rewriter, loc, 1);

    Value divisorValue = arith::ConstantOp::create(
        rewriter, loc,
        FloatAttr::get(rewriter.getF64Type(), divisor));

    // The outer loop traverses the first dimension.
    // The inner loop traverses the second dimension.
    // Both loops are sequential and lexicographically ordered.

    scf::ForOp outerLoop = scf::ForOp::create(
        rewriter, loc,
        lowerBound0, upperBound0, step);

    {
      OpBuilder::InsertionGuard outerGuard(rewriter);

      rewriter.setInsertionPointToStart(
          outerLoop.getBody());

      Value i = outerLoop.getInductionVar();

      scf::ForOp innerLoop = scf::ForOp::create(
          rewriter, loc,
          lowerBound1, upperBound1, step);

      {
        OpBuilder::InsertionGuard innerGuard(rewriter);

        rewriter.setInsertionPointToStart(
            innerLoop.getBody());

        Value j = innerLoop.getInductionVar();

        SmallVector<Value> values;

        // Load every stencil element in the original offset order.
        // Loads access the same memref that is updated by stores.
        for (Attribute attr : offsets) {
          auto pair = cast<ArrayAttr>(attr);

          int64_t offset0 =
              cast<IntegerAttr>(pair[0]).getInt();

          int64_t offset1 =
              cast<IntegerAttr>(pair[1]).getInt();

          Value index0 = i;
          Value index1 = j;

          if (offset0 != 0) {
            Value c0 = arith::ConstantIndexOp::create(
                rewriter, loc, offset0);

            index0 = arith::AddIOp::create(
                rewriter, loc, i, c0);
          }

          if (offset1 != 0) {
            Value c1 = arith::ConstantIndexOp::create(
                rewriter, loc, offset1);

            index1 = arith::AddIOp::create(
                rewriter, loc, j, c1);
          }

          Value loaded = memref::LoadOp::create(
              rewriter, loc, input, ValueRange{index0, index1});

          values.push_back(loaded);
        }

        // Preserve the exact order of the additions.
        Value sum = values[0];

        for (size_t k = 1; k < values.size(); ++k) {
          sum = arith::AddFOp::create(
              rewriter, loc, sum, values[k]);
        }

        Value result = arith::DivFOp::create(
            rewriter, loc, sum, divisorValue);

        memref::StoreOp::create(
            rewriter, loc, result, input, ValueRange{i, j});
      }
    }

    rewriter.eraseOp(op);
    return success();
  }
};


// ============================================================
// Pass: lower both stencil.apply and stencil.sweep
// ============================================================

class LowerStencilPass
    : public PassWrapper<
          LowerStencilPass,
          OperationPass<ModuleOp>> {

public:
  MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(
      LowerStencilPass)

  StringRef getArgument() const override {
    return "lower-stencil";
  }

  StringRef getDescription() const override {
    return "Lower stencil operations to Linalg, MemRef, and SCF";
  }

  void getDependentDialects(
      DialectRegistry &registry) const override {

    registry.insert<
        arith::ArithDialect,
        cf::ControlFlowDialect,
        linalg::LinalgDialect,
        memref::MemRefDialect,
        scf::SCFDialect>();
  }

  void runOnOperation() override {
    RewritePatternSet patterns(&getContext());

    patterns.add<
        ApplyOpLowering,
        SweepOpLowering>(&getContext());

    if (failed(applyPatternsGreedily(
            getOperation(), std::move(patterns)))) {
      signalPassFailure();
      return;
    }

    bool hasUnloweredStencil = false;

    getOperation().walk([&](ApplyOp remaining) {
      remaining.emitError(
          "could not lower this stencil.apply operation");
      hasUnloweredStencil = true;
    });

    getOperation().walk([&](SweepOp remaining) {
      remaining.emitError(
          "could not lower this stencil.sweep operation");
      hasUnloweredStencil = true;
    });

    if (hasUnloweredStencil) {
      signalPassFailure();
    }
  }
};

} // namespace

void registerLowerStencilPass() {
  PassRegistration<LowerStencilPass>();
}
