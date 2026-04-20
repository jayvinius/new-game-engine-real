#include <cstdlib>
#include <cstring>

#include "lua.h"
#include "lualib.h"
#include "luacode.h"

struct odin_luau_compile_options {
    int optimization_level;
    int debug_level;
    int type_info_level;
    int coverage_level;
    const char* vector_lib;
    const char* vector_ctor;
    const char* vector_type;
};

extern "C" {

lua_State* odin_luau_newstate()
{
    return luaL_newstate();
}

void odin_luau_close(lua_State* L)
{
    lua_close(L);
}

void odin_luau_openlibs(lua_State* L)
{
    luaL_openlibs(L);
}

void odin_luau_sandbox(lua_State* L)
{
    luaL_sandbox(L);
}

void odin_luau_sandboxthread(lua_State* L)
{
    luaL_sandboxthread(L);
}

void odin_luau_set_global_function(lua_State* L, const char* name, lua_CFunction fn)
{
    lua_pushcfunction(L, fn, name);
    lua_setglobal(L, name);
}

void odin_luau_set_package_function(lua_State* L, const char* package_name, const char* function_name, lua_CFunction fn)
{
    lua_getglobal(L, package_name);

    if (lua_isnil(L, -1))
    {
        lua_pop(L, 1);
        lua_newtable(L);
        lua_pushvalue(L, -1);
        lua_setglobal(L, package_name);
    }

    lua_pushcfunction(L, fn, function_name);
    lua_setfield(L, -2, function_name);
    lua_pop(L, 1);
}

char* odin_luau_compile(const char* source, size_t size, odin_luau_compile_options* options, size_t* out_size)
{
    if (!options)
        return luau_compile(source, size, nullptr, out_size);

    lua_CompileOptions wrapped = {};
    wrapped.optimizationLevel = options->optimization_level;
    wrapped.debugLevel = options->debug_level;
    wrapped.typeInfoLevel = options->type_info_level;
    wrapped.coverageLevel = options->coverage_level;
    wrapped.vectorLib = options->vector_lib;
    wrapped.vectorCtor = options->vector_ctor;
    wrapped.vectorType = options->vector_type;
    return luau_compile(source, size, &wrapped, out_size);
}

void odin_luau_free_bytecode(void* data)
{
    std::free(data);
}

int odin_luau_absindex(lua_State* L, int idx)
{
    return lua_absindex(L, idx);
}

int odin_luau_getglobal(lua_State* L, const char* name)
{
    return lua_getglobal(L, name);
}

int odin_luau_load(lua_State* L, const char* chunk_name, const unsigned char* data, size_t size, int env)
{
    return luau_load(L, chunk_name, reinterpret_cast<const char*>(data), size, env);
}

int odin_luau_pcall(lua_State* L, int nargs, int nresults, int errfunc)
{
    return lua_pcall(L, nargs, nresults, errfunc);
}

int odin_luau_gettop(lua_State* L)
{
    return lua_gettop(L);
}

void odin_luau_settop(lua_State* L, int idx)
{
    lua_settop(L, idx);
}

int odin_luau_type(lua_State* L, int idx)
{
    return lua_type(L, idx);
}

const char* odin_luau_typename(lua_State* L, int tp)
{
    return lua_typename(L, tp);
}

int odin_luau_getfield(lua_State* L, int idx, const char* key)
{
    return lua_getfield(L, idx, key);
}

int odin_luau_rawgeti(lua_State* L, int idx, int n)
{
    return lua_rawgeti(L, idx, n);
}

void odin_luau_pushnumber(lua_State* L, double value)
{
    lua_pushnumber(L, value);
}

void odin_luau_pushboolean(lua_State* L, int value)
{
    lua_pushboolean(L, value);
}

void odin_luau_pushstring(lua_State* L, const char* value)
{
    lua_pushstring(L, value);
}

double odin_luau_checknumber(lua_State* L, int arg)
{
    return luaL_checknumber(L, arg);
}

const char* odin_luau_checkstring(lua_State* L, int arg)
{
    return luaL_checkstring(L, arg);
}

double odin_luau_tonumberx(lua_State* L, int idx, int* isnum)
{
    return lua_tonumberx(L, idx, isnum);
}

int odin_luau_toboolean(lua_State* L, int idx)
{
    return lua_toboolean(L, idx);
}

const char* odin_luau_tolstring(lua_State* L, int idx, size_t* len)
{
    return lua_tolstring(L, idx, len);
}

}
