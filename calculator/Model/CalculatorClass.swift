
import Foundation

/// Протокол калькулятора
class CalculatorClass: Calculator{
    var hasPoint: Bool = false
    /// можно реализовывать только в ссылочном типе
    
    /// Представитель – объект, реагирующий на изменение внутреннего состояния калькулятора
    var delegate: CalculatorDelegate? = CalculatorController()
    var len: UInt = 5
    var frac: UInt = 3
    var result: Double? = nil
    /// Текущая операция
    var operation: Operation? = nil
    /// Правое значение - к нему пользователь добавляет цифры
    var input: Double? = nil
    var fractionDigits: UInt = 0 /// Количество текущих знаков после запятой в правом значении
    var countDigits: UInt = 0 //текущее число знаков в поле ввода
    var ten: Int = 1
    /// Инициализатор
    /// `inputLength` – максимальная длина поля ввода (количество символов)
    /// `fractionLength` – максимальное количество знаков после запятой
    required init(inputLength len: UInt, maxFraction frac: UInt) {
        self.len = len
        self.frac = frac
        for index in 1...frac {
            ten *= 10
        }
    }
    
    /// Добавить цифру к правому значению
    func addDigit(_ d: Int) {
        if (self.operation == nil) {
            if (self.result != nil) {
                if (self.countDigits < self.len) {
                    if (hasPoint == false) {
                        self.result = self.result! * 10 + Double(d)
                        delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
                    } else {
                        if (self.fractionDigits < self.frac) {
                            var string_input = "";
                            if (fractionDigits == 0) {
                                string_input = String(format: "%.1f", self.result!)
                                string_input.remove(at: string_input.index(before: string_input.endIndex))
                            }
                            else {
                                string_input = String(format: "%.\(fractionDigits)f", self.result!)
                            }
                            string_input.append(String(d))
                            self.result = Double(string_input)
                            fractionDigits+=1
                            delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
                        } else {
                            delegate?.calculatorDidInputOverflow(self)
                        }
                    }
                    countDigits += 1
                } else {
                    delegate?.calculatorDidInputOverflow(self)
                }
            } else {
                self.result = Double(d)
                self.countDigits += 1
                delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
            }
        } else {
            if (self.input != nil) {
                if (self.countDigits < self.len) {
                    if (hasPoint == false) {
                        self.input = self.input! * 10 + Double(d)
                        delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
                    } else {
                        if (self.fractionDigits < self.frac) {
                            var string_input = "";
                            if (fractionDigits == 0) {
                                string_input = String(format: "%.1f", self.input!)
                                string_input.remove(at: string_input.index(before: string_input.endIndex))
                            }
                            else {
                                string_input = String(format: "%.\(fractionDigits)f", self.input!)
                            }
                            string_input.append(String(d))
                            self.input = Double(string_input)
                            fractionDigits += 1
                            delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
                        } else {
                            delegate?.calculatorDidInputOverflow(self)
                        }
                    }
                } else {
                    delegate?.calculatorDidInputOverflow(self)
                }
            } else {
                self.input = Double(d)
                self.countDigits += 1
                delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
            }
        }
    }
    
    /// Добавить точку к правому значению
    func addPoint() {
        if (self.operation == nil) {
            if (self.result == nil) {
                addDigit(0)
            }
            self.hasPoint = true
            delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
        } else {
            if (self.input == nil) {
                addDigit(0)
            }
            self.hasPoint = true
            delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
        }
    }

    /// Добавить операцию, если операция уже задана,
    /// вычислить предыдущее значение
    func addOperation(_ op: Operation) {
        if (op == Operation.sign) {
            if (self.input != nil) {
                self.input! *= (-1)
                delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
            } else if (self.result != nil) {
                self.result! *= (-1)
                delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
            }
            return
        }
        if (op == Operation.perc) {
            if (self.input != nil) {
                self.input! /= 100
                self.countDigits = countNumAll(input!)
                self.fractionDigits = countNumAfterPoint(input!)
                if (self.countDigits > len) {
                    delegate?.calculatorDidInputOverflow(self)
                }
                if (self.fractionDigits > frac) {
                    self.input! = Double(round(Double(ten) * self.input!) / Double(ten))
                    self.fractionDigits = self.frac
                }
                delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
            } else if (self.result != nil) {
                self.result! /= 100
                
                self.countDigits = countNumAll(result!)
                self.fractionDigits = countNumAfterPoint(result!)
                if (self.countDigits > len) {
                    delegate?.calculatorDidInputOverflow(self)
                }
                if (self.fractionDigits > frac) {
                    self.result! = Double(round(Double(ten) * self.result!) / Double(ten))
                    self.fractionDigits = self.frac
                }
                delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
            }
            return
        }

        self.hasPoint = false
        self.fractionDigits = 0
        self.countDigits = 0

        if (self.operation == nil) {
            self.operation = op
        } else {
            compute()
            self.operation = op
        }
        //delegate?.calculatorDidUpdateValue(self, with: self.input!, valuePrecision: self.fractionDigits)
    }
    
    /// Вычислить значение выражения и записать его в левое значение
    func compute() {
        if (self.input == nil) || (self.result == nil) || (self.operation == nil) {
            return
        }
        switch (self.operation!){
        case Operation.add:
            self.result = self.result! + self.input!
        case Operation.sub:
            self.result = self.result! - self.input!
        case Operation.mul:
            self.result = self.result! * self.input!
        case Operation.div:
            if (input != 0.0) {
                self.result = self.result! / self.input!
            } else {
                delegate?.calculatorDidNotCompute(self, withError: "Division by zero")
                return
            }
        default:
            return
        }
        
        self.countDigits = countNumAll(result!)
        self.fractionDigits = countNumAfterPoint(result!)
        if (self.countDigits > len) {
            delegate?.calculatorDidInputOverflow(self)
        }
        if (self.fractionDigits > frac) {
            self.result! = Double(round(Double(ten) * self.result!) / Double(ten))
            self.fractionDigits = self.frac
        }
        self.operation = nil
        self.input = nil
        delegate?.calculatorDidUpdateValue(self, with: self.result!, valuePrecision: self.fractionDigits)
    }
    
    /// Очистить правое значение
    func clear() {
        self.input = nil
        self.hasPoint = false
        self.fractionDigits = 0
        self.countDigits = 0
        delegate?.calculatorDidClear(self, withDefaultValue: self.input, defaultPrecision: self.fractionDigits)
    }
    
    /// Очистить всё выражение
    func reset() {
        self.result = nil
        self.input = nil
        self.operation = nil
        self.hasPoint = false
        self.fractionDigits = 0
        self.countDigits = 0
        delegate?.calculatorDidClear(self, withDefaultValue: self.input, defaultPrecision: self.fractionDigits)
        delegate?.calculatorDidClear(self, withDefaultValue: self.result, defaultPrecision: self.fractionDigits)
    }
    
    func countNumAfterPoint (_ num: Double) -> UInt {
        var result: UInt = 0
        let num_string = "\(num)"
        let dec_part = num_string.suffix(from: (num_string.firstIndex(of: ".") ?? num_string.endIndex))
        result = UInt(dec_part.count - 1)
        if (dec_part==".0") {
            result = 0
        }
        return result
    }
    
    func countNumAll (_ num: Double) -> UInt {
        var result: UInt = 0
        let num_string = "\(num)"
        result = UInt(num_string.count)
        return result
    }
}
