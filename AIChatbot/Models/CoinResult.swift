import Foundation

struct CoinResult: Codable, Equatable {
  var name: String = "Unknown"
  var country: String = "Unknown"
  var year: String = "Unknown"
  var issued: String = "Unknown"
  var inCirculation: String = "Unknown"
  var metal: String = "Unknown"
  var weight: String = "Unknown"
  var diameter: String = "Unknown"
  var estimatedValue: String = "Unknown"
  var notes: String = ""
  var confidence: String = "Unknown"
  var denomination: String = "Unknown"
  var composition: String = "Unknown"
  var shape: String = "Unknown"
  var edge: String = "Unknown"
  var mint: String = "Unknown"
  var obverse: String = "Unknown"
  var reverse: String = "Unknown"
  var about: String = ""
  enum CodingKeys: String, CodingKey {
    case name, country, year, issued, inCirculation, metal, weight, diameter, estimatedValue, notes,
      confidence, denomination, composition, shape, edge, mint, obverse, reverse, about
  }
  init() {}
  init(from decoder: Decoder) throws {
    let c = try decoder.container(keyedBy: CodingKeys.self)
    func value(_ key: CodingKeys, fallback: String = "Unknown") -> String {
      if let text = try? c.decode(String.self, forKey: key) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
      }
      if let integer = try? c.decode(Int.self, forKey: key) { return String(integer) }
      if let number = try? c.decode(Double.self, forKey: key) { return String(number) }
      return fallback
    }
    name = value(.name)
    country = value(.country)
    year = value(.year)
    issued = value(.issued)
    inCirculation = value(.inCirculation)
    metal = value(.metal)
    weight = value(.weight)
    diameter = value(.diameter)
    estimatedValue = value(.estimatedValue)
    notes = value(.notes, fallback: "")
    confidence = value(.confidence)
    denomination = value(.denomination)
    composition = value(.composition)
    shape = value(.shape)
    edge = value(.edge)
    mint = value(.mint)
    obverse = value(.obverse)
    reverse = value(.reverse)
    about = value(.about, fallback: "")
  }
}
