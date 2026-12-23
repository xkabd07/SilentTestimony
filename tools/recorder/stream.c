/* Offline local capture sink for Godot 4.8 x86_64. No scene access, hooks,
 * timing changes or disk cache. One sequence-numbered frame and the matching
 * stereo mix per MovieWriter call, or a failed recording. Build separately
 * from the game, using --dump-gdextension-interface in the same engine.
 * The GDExtension is dormant on normal starts; only the movie tool supplies
 * the process-local random pipe token. There are no network endpoints. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "gdextension_interface.h"

typedef struct { uint64_t storage; } Name;
typedef struct { uint64_t storage[2]; } Bytes;
typedef GDExtensionClassCallVirtual Callback;
typedef GDExtensionMethodBindPtr Method;
typedef GDExtensionObjectPtr Obj;
typedef GDExtensionConstTypePtr Arg;
typedef GDExtensionTypePtr Out;
typedef GDExtensionClassInstancePtr Self;
typedef GDExtensionInterfaceGetProcAddress Lookup;
static Lookup api;
static GDExtensionClassLibraryPtr lib;
static Obj writer;
static Name type, parent;
#define IMPORT(T,name) ((GDExtensionInterface##T)api(name))
static GDExtensionInterfaceStringNameNewWithLatin1Chars make_name;
static GDExtensionInterfaceObjectMethodBindPtrcall call;
static GDExtensionInterfaceRefGetObject get_ref;
static GDExtensionInterfacePackedByteArrayOperatorIndexConst data_at;
static GDExtensionPtrBuiltInMethod count, append_string;
static GDExtensionPtrDestructor free_name, free_bytes, free_string;
static Method post, add, pixels, format;
static HANDLE stream=INVALID_HANDLE_VALUE;
static uint32_t width,height,rate,serial,failed;
static int send_all(const void *source, DWORD n) {
    const uint8_t *p=source;
    if (failed) return 0;
    while(n) {
        DWORD w=0;
        if(!WriteFile(stream,p,n,&w,NULL) || !w){
            fprintf(stderr,"CAPTURE: write failed at frame %u; Windows %lu\n",serial,GetLastError());
            failed=1;
            return 0;
        }
        n-=w; p+=w;
    }
    return 1;
}
static void audio_rate(Self w,const Arg *args,Out out){*(int64_t*)out=48000;}
static void speakers(Self w,const Arg *args,Out out){*(int64_t*)out=0;}
static void handles(Self w,const Arg *args,Out out){
    char path[4096];
    int64_t n=IMPORT(StringToUtf8Chars,"string_to_utf8_chars")(args[0],path,sizeof(path));
    *(uint8_t*)out=(n>6 && n<sizeof(path) && memcmp(path+n-6,".stcap",6)==0);
}
static void extensions(Self w,const Arg *args,Out out){
    Name ext;
    IMPORT(StringNewWithLatin1Chars,"string_new_with_latin1_chars")(&ext,"stcap");
    const Arg p[]={&ext};
    uint64_t ok=0;
    append_string(out,p,&ok,1);
    free_string(&ext);
}
static void begin(Self w,const Arg *args,Out out){
    *(int64_t*)out=1;
    char nonce[64],path[112];
    DWORD n=GetEnvironmentVariableA("ST_MOVIE_TOKEN",nonce,sizeof(nonce));
    if(n!=32 || strspn(nonce,"0123456789abcdef")!=32 || stream!=INVALID_HANDLE_VALUE)return;
    width=((const uint32_t*)args[0])[0];height=((const uint32_t*)args[0])[1];
    rate=*(const uint32_t*)args[1];
    if(rate!=30 || width!=1920 || height!=1080)return;
    snprintf(path,sizeof(path),"\\\\.\\pipe\\SilentTestimony_%s",nonce);
    stream=CreateFileA(path,GENERIC_WRITE,0,NULL,OPEN_EXISTING,0,NULL);
    if(stream==INVALID_HANDLE_VALUE){fprintf(stderr,"CAPTURE: cannot open local stream %lu\n",GetLastError());return;}
    serial=0;failed=0;
    const uint32_t header[]={0x31435453,width,height,rate,48000,2};
    if(!send_all(header,sizeof(header)))return;
    fprintf(stdout,"STCAP begin %ux%u fps=%u stereo 48000\n",width,height,rate);
    fflush(stdout);
    *(int64_t*)out=0;
}
static void frame(Self w,const Arg *args,Out out){
    *(int64_t*)out=1;
    if(failed || stream==INVALID_HANDLE_VALUE)return;
    Obj image=get_ref(args[0]);
    const int32_t *audio=*(const int32_t *const*)args[1];
    if(!image || !audio){failed=1;fprintf(stderr,"CAPTURE: missing frame or mix\n");return;}
    int64_t fmt=-1,sz=-1;
    Bytes data={{0}};
    call(format,image,NULL,&fmt);
    call(pixels,image,NULL,&data);
    count(&data,NULL,&sz,0);
    const uint32_t audio_size=48000/rate*2*4;
    if((fmt!=4 && fmt!=5) || sz!=width*height*(fmt-1)){
        failed=1;fprintf(stderr,"CAPTURE: unhandled format %lld, %lld bytes\n",(long long)fmt,(long long)sz);
    }else{
        const uint32_t block[]={0x4D415246,serial,(uint32_t)fmt,(uint32_t)sz,audio_size};
        if(send_all(block,sizeof(block)) && send_all(data_at(&data,0),(DWORD)sz) && send_all(audio,audio_size)){
            serial++;
            *(int64_t*)out=0;
        }
    }
    free_bytes(&data);
}
static void finish(Self w,const Arg *args,Out out){
    if(stream==INVALID_HANDLE_VALUE)return;
    const uint32_t eof[]={0x21444E45,serial,0,0,0};
    if(!failed && send_all(eof,sizeof(eof)))fprintf(stdout,"STCAP sealed %u\n",serial);
    CloseHandle(stream);stream=INVALID_HANDLE_VALUE;
}
static Callback virtual_method(void *ctx,GDExtensionConstStringNamePtr name,uint32_t hash){
    switch(hash){
        case 3905245786u:return audio_rate;
        case 2549190337u:return speakers;
        case 3927539163u:return handles;
        case 1139954409u:return extensions;
        case 1866453460u:return begin;
        case 2784607037u:return frame;
        case 3218959716u:return finish;
        default:return NULL;
    }
}
static Method bind(const char *cls,const char *func,uint32_t hash){
    Name c,f;
    make_name(&c,cls,0);make_name(&f,func,0);
    Method m=IMPORT(ClassdbGetMethodBind,"classdb_get_method_bind")(&c,&f,hash);
    free_name(&f);free_name(&c);
    return m;
}
static GDExtensionPtrBuiltInMethod builtin(GDExtensionVariantType t,const char *f,uint32_t hash){
    Name n;make_name(&n,f,0);
    GDExtensionPtrBuiltInMethod m=IMPORT(VariantGetPtrBuiltinMethod,"variant_get_ptr_builtin_method")(t,&n,hash);
    free_name(&n);return m;
}
static Obj create(void *ctx,GDExtensionBool notify){
    Obj obj=IMPORT(ClassdbConstructObject3,"classdb_construct_object3")(&parent);
    IMPORT(ObjectSetInstance,"object_set_instance")(obj,&type,obj);
    if(notify){
        const int64_t event=0;const uint8_t reverse=0;
        const Arg params[]={&event,&reverse};
        call(post,obj,params,NULL);
    }
    return obj;
}
static void retire(void *ctx,Self instance){if(instance==writer)writer=NULL;}
static void init(void *ctx,GDExtensionInitializationLevel level){
    if(level!=GDEXTENSION_INITIALIZATION_SCENE)return;
    char session[64];
    if(GetEnvironmentVariableA("ST_MOVIE_TOKEN",session,sizeof(session))!=32 ||
       strspn(session,"0123456789abcdef")!=32)return;
    make_name=IMPORT(StringNameNewWithLatin1Chars,"string_name_new_with_latin1_chars");
    call=IMPORT(ObjectMethodBindPtrcall,"object_method_bind_ptrcall");
    get_ref=IMPORT(RefGetObject,"ref_get_object");
    data_at=IMPORT(PackedByteArrayOperatorIndexConst,"packed_byte_array_operator_index_const");
    GDExtensionInterfaceVariantGetPtrDestructor dest=IMPORT(VariantGetPtrDestructor,"variant_get_ptr_destructor");
    free_name=dest(GDEXTENSION_VARIANT_TYPE_STRING_NAME);
    free_bytes=dest(GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY);
    free_string=dest(GDEXTENSION_VARIANT_TYPE_STRING);
    count=builtin(GDEXTENSION_VARIANT_TYPE_PACKED_BYTE_ARRAY,"size",3173160232u);
    append_string=builtin(GDEXTENSION_VARIANT_TYPE_PACKED_STRING_ARRAY,"append",816187996u);
    post=bind("Object","notification",4023243586u);
    add=bind("MovieWriter","add_writer",4023702871u);
    pixels=bind("Image","get_data",2362200018u);
    format=bind("Image","get_format",3847873762u);
    if(!count || !append_string || !post || !add || !pixels || !format){
        fprintf(stderr,"CAPTURE: binding failed\n");return;
    }
    make_name(&type,"TestimonyMovieWriter",0);make_name(&parent,"MovieWriter",0);
    GDExtensionClassCreationInfo6 def={0};
    def.is_exposed=1;
    def.create_instance_func=create;
    def.free_instance_func=retire;
    def.get_virtual_func=virtual_method;
    IMPORT(ClassdbRegisterExtensionClass6,"classdb_register_extension_class6")(lib,&type,&parent,&def);
    writer=create(NULL,1);
    const Arg arg[]={&writer};
    call(add,NULL,arg,NULL);
    fprintf(stdout,"STCAP writer registered\n");fflush(stdout);
}
static void deinit(void *ctx,GDExtensionInitializationLevel level){
    if(level!=GDEXTENSION_INITIALIZATION_SCENE || !type.storage)return;
    if(writer)IMPORT(ObjectDestroy,"object_destroy")(writer);
    if(stream!=INVALID_HANDLE_VALUE){CloseHandle(stream);stream=INVALID_HANDLE_VALUE;}
    IMPORT(ClassdbUnregisterExtensionClass,"classdb_unregister_extension_class")(lib,&type);
    free_name(&type);free_name(&parent);
}
__declspec(dllexport) GDExtensionBool testimony_writer_init(Lookup proc,GDExtensionClassLibraryPtr l,GDExtensionInitialization *initout){
    GDExtensionGodotVersion v={0};
    api=proc;lib=l;
    IMPORT(GetGodotVersion,"get_godot_version")(&v);
    if(sizeof(void*)!=8 || v.major!=4 || v.minor!=8)return 0;
    initout->minimum_initialization_level=GDEXTENSION_INITIALIZATION_SCENE;
    initout->initialize=init;
    initout->deinitialize=deinit;
    initout->userdata=NULL;return 1;
}
