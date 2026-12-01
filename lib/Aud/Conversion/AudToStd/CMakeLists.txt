add_mlir_library(AudConversion
    AudToStdPass.cpp
    Utils/WaveGen.cpp
    Patterns/Arithmetic.cpp
    Patterns/Envelope.cpp
    Patterns/Sequence.cpp
    Patterns/Oscillator.cpp
    Patterns/Combinators.cpp
    Patterns/Cast.cpp

    LINK_LIBS PUBLIC
    MLIRAud
    MLIRArithDialect
    MLIRFuncDialect
    MLIRFuncTransforms
    MLIRMathDialect
    MLIRMemRefDialect
    MLIRSCFDialect
    MLIRPass
    MLIRTransformUtils
)