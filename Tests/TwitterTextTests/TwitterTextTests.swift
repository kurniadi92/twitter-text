//  twitter-text
//
//  Copyright (c) Paweł Madej 2020 | Twitter: @PawelMadejCK
//  License: MIT (see LICENCE files for details)

import XCTest
import CoreFoundation
@testable import TwitterText

final class TwitterTextTests: XCTestCase {
    func testExtract() {
        let filename = conformanceRootDirectory.appendingPathComponent("extract.json")
        guard let jsonData = try? String(contentsOf: filename, encoding: .utf8).data(using: .utf8),
              let validation = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
            XCTFail("Invalid test data: \(filename)")
            return
        }

        guard let tests = validation["tests"] as? [String: Any],
              let urls = tests["urls"] as? [[String: Any]],
              let urlsWithIndices = tests["urls_with_indices"] as? [[String: Any]],
              let hashtags = tests["hashtags"] as? [[String: Any]],
              let hashtagsFromAstral = tests["hashtags_from_astral"] as? [[String: Any]],
              let hashtagsWithIndices = tests["hashtags_with_indices"] as? [[String: Any]] else {
            XCTFail()
            return
        }

        // MARK: URLs
        for testCase in urls {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [String] else {
                XCTFail()
                break
            }

            let results = TwitterText.urls(in: text)

            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedText = expected[index]
                    let entity = results[index]

                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedText, actualText, "\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }
                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }

        // MARK: URLs with indices
        for testCase in urlsWithIndices {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [[String: Any]] else {
                XCTFail()
                break
            }

            let results = TwitterText.urls(in: text)

            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedDict = expected[index]

                    guard let expectedUrl = expectedDict["url"] as? String,
                          let expectedIndices = expectedDict["indices"] as? [Int] else {
                        XCTFail()
                        return
                    }

                    let expectedStart = expectedIndices[0]
                    let expectedEnd = expectedIndices[1]
                    if expectedEnd < expectedStart {
                        XCTFail("Expected start '\(expectedStart)' is greater than expected end '\(expectedEnd)'")
                    }

                    let expectedRange = NSMakeRange(expectedStart, expectedEnd - expectedStart)

                    let entity = results[index]
                    let actualRange = entity.range
                    guard let range = Range(actualRange, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedUrl, actualText, "\(testCase)")
                    XCTAssertTrue(NSEqualRanges(expectedRange, actualRange),
                                  "\(NSStringFromRange(expectedRange)) != \(NSStringFromRange(actualRange))\n\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }

                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }

        // MARK: Hashtags
        for testCase in hashtags {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [String] else {
                XCTFail()
                break
            }

            let results = TwitterText.hashtags(in: text, checkingURLOverlap: true)

            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedText = expected[index]
                    let entity = results[index]

                    var r = entity.range
                    r.location += 1
                    r.length -= 1
                    guard let range = Range(r, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedText, actualText, "\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }

                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }

        // MARK: Hashtags from Astral
        for testCase in hashtagsFromAstral {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [String] else {
                XCTFail()
                break
            }
            let results = TwitterText.hashtags(in: text, checkingURLOverlap: true)

            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedText = expected[index]
                    let entity = results[index]

                    var r = entity.range
                    r.location += 1
                    r.length -= 1
                    guard let range = Range(r, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedText, actualText, "\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }

                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }

        // MARK: Hashtags with indices
        for testCase in hashtagsWithIndices {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [[String: Any]] else {
                XCTFail()
                break
            }

            let results = TwitterText.hashtags(in: text, checkingURLOverlap: true)

            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedDict = expected[index]

                    guard let expectedHashtag = expectedDict["hashtag"] as? String,
                          let expectedIndices = expectedDict["indices"] as? [Int] else {
                        XCTFail()
                        break
                    }

                    let expectedStart = expectedIndices[0]
                    let expectedEnd = expectedIndices[1]

                    if expectedEnd < expectedStart {
                        XCTFail("Expected start (\(expectedStart)) is greater than expected end (\(expectedEnd))")
                    }

                    let expectedRange = NSMakeRange(expectedStart, expectedEnd - expectedStart)
                    let entity = results[index]
                    let actualRange = entity.range

                    var r = actualRange
                    r.location += 1
                    r.length -= 1
                    guard let range = Range(r, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedHashtag, actualText, "\(testCase)")
                    XCTAssertTrue(NSEqualRanges(expectedRange, actualRange), "\(NSStringFromRange(expectedRange)) != \(NSStringFromRange(actualRange)), \(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }

                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }
    }

    func testValidate() {
        let filename = conformanceRootDirectory.appendingPathComponent("validate.json")
        guard let jsonData = try? String(contentsOf: filename, encoding: .utf8).data(using: .utf8),
              let validation = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
            XCTFail("Invalid test data: \(filename)")
            return
        }

        guard let tests = validation["tests"] as? [String: Any] else {
            XCTFail()
            return
        }

        let lengths = tests["lengths"] as? [[String: Any]] ?? []

        for testCase in lengths {
            guard var text = testCase["text"] as? String else {
                XCTFail()
                break
            }
            text = stringByParsingUnicodeEscapes(string: text)

            let expected = testCase["expected"] as? Int
            let len = TwitterText.tweetLength(text: text)

            XCTAssertEqual(len, expected, "Length should be the same")
        }
    }

    func testTlds() {
        let filename = conformanceRootDirectory.appendingPathComponent("tlds.json")
        guard let jsonData = try? String(contentsOf: filename, encoding: .utf8).data(using: .utf8),
              let validation = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] else {
            XCTFail("Invalid test data: \(filename)")
            return
        }

        guard let tests = validation["tests"] as? [String: Any] else {
            XCTFail()
            return
        }

        guard let country = tests["country"] as? [[String: Any]],
              let generic = tests["generic"] as? [[String: Any]] else {
            XCTFail()
            return
        }

        // MARK: URLs with ccTLD
        for testCase in country {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [String] else {
                XCTFail()
                break
            }

            let results = TwitterText.urls(in: text)
            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedText = expected[index]
                    let entity = results[index]
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedText, actualText, "\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }
                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }

        // MARK: URLs with gTLD
        for testCase in generic {
            guard let text = testCase["text"] as? String,
                  let expected = testCase["expected"] as? [String] else {
                XCTFail()
                break
            }

            let results = TwitterText.urls(in: text)
            if results.count == expected.count {
                for index in 0..<results.count {
                    let expectedText = expected[index]
                    let entity = results[index]
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    let actualText = String(text[range])

                    XCTAssertEqual(expectedText, actualText, "\(testCase)")
                }
            } else {
                var resultTexts: [String] = []
                for entity in results {
                    guard let range = Range(entity.range, in: text) else {
                        XCTFail()
                        break
                    }
                    resultTexts.append(String(text[range]))
                }
                XCTFail("Matching count is different: \(expected.count) != \(results.count)\n\(testCase)\n\(resultTexts)")
            }
        }
    }

    func stringByParsingUnicodeEscapes(string: String) -> String {
        var string = string

        var regex: NSRegularExpression? = nil
        if regex == nil {
            regex = try? NSRegularExpression.init(pattern: "\\\\U([0-9a-fA-F]{8}|[0-9a-fA-F]{4})",
                                                   options: [])
        }

        var index = 0
        while index < string.count {
            guard let result = regex?.firstMatch(in: string,
                                                  options: [],
                                                  range: NSMakeRange(index, string.count - index)) else {
                break
            }

            let patternRange = result.range
            let hexRange = result.range(at: 1)
            var resultLength = 1

            if hexRange.location != NSNotFound, let rHexRange = Range(hexRange, in: string) {
                let hexString = String(string[rHexRange])
                let value = strtol(NSString(string: hexString).utf8String!, nil, 16)

                if value < 0x10000 {
                    string = string.replacingCharacters(in: Range(patternRange, in: string)!,
                                                        with: String(unichar(value)))
                } else {
                    var surrogates: [unichar] = Array.init(repeating: unichar(), count: 2)

                    if CFStringGetSurrogatePairForLongCharacter(UTF32Char(value), &surrogates) {
                        guard let range = Range(patternRange, in: string) else {
                            break
                        }
                        string = string.replacingCharacters(in: range,
                                                            with: NSString(characters: surrogates, length: 2) as String)
                        resultLength = 2
                    }
                }
            }

            index = patternRange.location + resultLength
        }

        return string
    }

    var conformanceRootDirectory: URL {
        return URL(fileURLWithPath: #file)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("json-conformance")
    }
}
