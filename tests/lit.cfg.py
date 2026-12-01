# -*- Python -*-
# Configuração do lit para os testes do dialeto aud.
#
# Uso (a partir da raiz do projeto):
#   pip install lit
#   lit -v test
#
# Variáveis de ambiente (opcionais):
#   SYMPHONY_BUILD  diretório de build            (padrão: <raiz>/build)
#   LLVM_BIN        pasta com FileCheck, etc.     (padrão: <raiz>/.local/llvm/bin)

import os
import shutil

import lit.formats

config.name = "Aud"
config.test_format = lit.formats.ShTest(execute_external=False)
config.suffixes = [".mlir"]
config.test_source_root = os.path.dirname(__file__)

root = os.path.abspath(os.path.join(config.test_source_root, ".."))
build = os.path.abspath(os.environ.get("SYMPHONY_BUILD", os.path.join(root, "build")))
llvm_bin = os.environ.get("LLVM_BIN", os.path.join(root, ".local", "llvm", "bin"))

config.test_exec_root = os.path.join(build, "test")

path = os.pathsep.join([os.path.join(build, "bin"), llvm_bin, os.environ.get("PATH", "")])
config.environment["PATH"] = path

for tool in ("aud-opt", "FileCheck"):
    if shutil.which(tool, path=path) is None:
        lit_config.warning("'%s' not found in PATH: %s" % (tool, path))
