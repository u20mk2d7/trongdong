#include <iostream>
#include <iomanip>
#include <cmath>
#include "compound_interest.cpp"

int main() {
    double principal, monthlyContribution, annualRate;
    int years;

    std::cout << "=== C++ Compound Interest Calculator ===\n\n";

    std::cout << "Enter initial deposit ($): ";
    std::cin >> principal;

    std::cout << "Enter monthly contribution ($): ";
    std::cin >> monthlyContribution;

    std::cout << "Enter annual interest rate (%): ";
    std::cin >> annualRate;

    std::cout << "Enter number of years: ";
    std::cin >> years;

    calculateCompoundInterest(principal, monthlyContribution, annualRate, years);

    return 0;
}