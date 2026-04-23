//
//  SeismicBuffer.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation

struct SeismicBuffer {
    var sensors: [[Double]]
    let channelCount = 10
    let windowSize = 60000

    init() {
        self.sensors = Array(repeating: Array(repeating: 0.0, count: 60000), count: 10)
    }
}
