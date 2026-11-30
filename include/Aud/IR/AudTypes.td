#ifndef AUD_TYPES
#define AUD_TYPES

include "mlir/IR/AttrTypeBase.td"
include "Aud/IR/AudDialect.td"

class Aud_Type<string name, string typeMnemonic, list<Trait> traits = []>
    : TypeDef<Aud_Dialect, name, traits> {
  let mnemonic = typeMnemonic;
}

def Aud_SigType : Aud_Type<"Sig", "sig"> {
  let summary = "Audio signal: a buffer of samples";
  let parameters = (ins "Type":$elementType, "int64_t":$length);
  let assemblyFormat = "`<` $elementType `,` custom<SigLength>($length) `>`";
  let genVerifyDecl = 1;
  let extraClassDeclaration = [{
    bool hasStaticLength() const { return getLength() >= 0; }
  }];
}

#endif // AUD_TYPES