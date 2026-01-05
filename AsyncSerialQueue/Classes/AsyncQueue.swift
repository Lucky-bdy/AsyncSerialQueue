//
//  AsyncQueue.swift
//  AsyncSerialQueue
//
//  Created by mac on 2026/1/5.
//

import Foundation


actor AsyncQueue {
    private var lastTask: Task<Void, Never>?
    private var isCancelled: Bool = false

    func run(_ block: @escaping () async -> Void) async {
        if isCancelled {
            return
        }

        let previous = lastTask

        let task = Task {
            if let previous {
                await previous.value
            }

            if Task.isCancelled || isCancelled {
                return
            }

            await block()
        }

        lastTask = task
        
        await task.value
    }
    
    
    func cancelAll() {
        isCancelled = true
        lastTask?.cancel()
        lastTask = nil
    }

}

