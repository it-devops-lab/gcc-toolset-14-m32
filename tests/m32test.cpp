#include <format>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>
#include <ranges>
int main() {
    std::vector<int> v{1,2,3,4,5};
    auto sq = v | std::views::transform([](int x){ return x*x; });
    std::string s;
    for (int x : sq) s += std::format("{} ", x);
    std::cout << std::format("sizeof(void*)={} gcc={}.{} squares: {}\n",
                             sizeof(void*), __GNUC__, __GNUC_MINOR__, s);
    std::cout << "cwd exists: " << std::filesystem::exists(std::filesystem::current_path()) << "\n";
}
