import sys, os
from pathlib import Path
os.environ['OPENVINO_TELEMETRY_DISABLED']='1'
os.environ['HF_HUB_OFFLINE']='1'
os.environ['DO_NOT_TRACK']='1'
os.environ['TRANSFORMERS_OFFLINE']='1'
sys.path.insert(0,str(Path(__file__).parent/'ov_lib'))
import openvino as ov
from openvino_tokenizers import convert_tokenizer
from transformers import Qwen2TokenizerFast
model="tools/synthesis/voice_ov"
tok=Qwen2TokenizerFast.from_pretrained(model,local_files_only=True)
print(len(tok),tok("两点停暖。"))
ir=convert_tokenizer(tok,with_detokenizer=False,add_special_tokens=False)
ov.save_model(ir,model+"/openvino_tokenizer.xml")
samples=["两点停暖，六点才轮回来。先找水。","<|im_start|>assistant\n这话是怎么说的？<|im_end|>\n","纪行舟和白序。"]
cc=ov.Core().compile_model(model+'/openvino_tokenizer.xml','CPU')
for sample in samples:
    record=cc([sample])['input_ids'][0].tolist()
    print(record)
    assert record==tok(sample,add_special_tokens=False).input_ids
print('PASS')
