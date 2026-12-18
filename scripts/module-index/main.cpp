#include <Luau/Allocator.h>
#include <Luau/Ast.h>
#include <Luau/Parser.h>

#include <algorithm>
#include <iostream>
#include <set>
#include <string>
#include <vector>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#endif

struct Analysis : Luau::AstVisitor
{
    bool eligible = true;
    std::set<std::string> globals;
    std::vector<size_t> starts{0};
    std::vector<size_t> bodies;

    void record(Luau::AstExpr* target)
    {
        if (auto global = target->as<Luau::AstExprGlobal>())
            globals.insert(global->name.value);
    }

    bool visit(Luau::AstStatAssign* node) override
    {
        for (auto target : node->vars)
            record(target);
        return true;
    }

    bool visit(Luau::AstStatCompoundAssign* node) override
    {
        record(node->var);
        return true;
    }

    bool visit(Luau::AstStatFunction* node) override
    {
        record(node->name);
        return true;
    }

    bool visit(Luau::AstStatTypeFunction*) override
    {
        return false;
    }

    bool visit(Luau::AstExprGlobal* node) override
    {
        const std::string name = node->name.value;
        if (name == "getfenv" || name == "setfenv" || name == "loadstring")
            eligible = false;
        return true;
    }

    bool visit(Luau::AstExprFunction* node) override
    {
        auto start = node->body->location.begin;
        bodies.push_back(starts.at(start.line) + start.column + 1);
        return true;
    }
};

static void analyze(const std::string& source)
{
    Luau::Allocator allocator;
    Luau::AstNameTable names(allocator);
    auto result = Luau::Parser::parse(source.data(), source.size(), names, allocator);
    if (!result.root || !result.errors.empty() || source.find("__jestEvaluation") != std::string::npos ||
        source.find("loadmodule") != std::string::npos)
        return;

    Analysis plan;
    for (size_t i = 0; i < source.size(); ++i)
        if (source[i] == '\n')
            plan.starts.push_back(i + 1);
    result.root->visit(&plan);
    if (!plan.eligible)
        return;

    for (auto& name : plan.globals)
        std::cout << name << ' ';
    std::cout << '|';
    std::sort(plan.bodies.begin(), plan.bodies.end());
    for (size_t offset : plan.bodies)
        std::cout << offset << ' ';
}

// Read a decimal byte length and newline before each source. Emit one line
// per input. A blank line tells the host to give the module a fresh copy.
int main()
{
#ifdef _WIN32
    _setmode(_fileno(stdin), _O_BINARY);
#endif
    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);
    while (std::cin.peek() != EOF)
    {
        size_t length;
        if (!(std::cin >> length) || std::cin.get() != '\n' || length > 64 * 1024 * 1024)
            return 1;
        std::string source(length, '\0');
        if (!std::cin.read(source.data(), length))
            return 1;
        analyze(source);
        std::cout << '\n';
    }
    return std::cout ? 0 : 1;
}
