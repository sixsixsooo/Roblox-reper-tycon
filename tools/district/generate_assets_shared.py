import json
def dump(file,content):
    if not file.exists() or file.read_text(encoding="utf-8")!=content:file.write_text(content,encoding="utf-8")
def lua(x):
    if isinstance(x,dict):return '{'+','.join(str(k)+'='+lua(v) for k,v in x.items())+'}'
    if isinstance(x,(tuple,list)):return '{'+','.join(lua(v) for v in x)+'}'
    if isinstance(x,float):return str(round(x,5))
    return json.dumps(x)
