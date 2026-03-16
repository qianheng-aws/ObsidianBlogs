---
publish: true
tags:
  - graph-db
---

[[MongoDB]] $graphLookup 的实现分为两个主要部分：

  1. 文档源定义 (DocumentSource)

  文件: src/mongo/db/pipeline/document_source_graph_lookup.h/cpp

  主要功能：
  - 解析: createFromBson() 解析 BSON 规范，提取 from, as, startWith, connectFromField, connectToField, maxDepth, depthField, restrictSearchWithMatch 参数
  - 参数存储: GraphLookUpParams 结构体保存所有配置
  - 优化: optimizeAt() 可以吸收后续的 $unwind 阶段（如果是对 as 字段的 unwind）
  - 序列化: serializeToArray() 将阶段序列化回 BSON

  2. 执行阶段 (Stage)

  文件: src/mongo/db/exec/agg/graph_lookup_stage.h/cpp

  核心算法是广度优先搜索 (BFS)，在 doBreadthFirstSearch() 中实现：

  performSearch()
    └── doBreadthFirstSearch()
          ├── makeQueryFromQueue()     // 构建 $match 查询
          ├── makePipeline()           // 创建子管道查询 from 集合
          └── addToVisitedAndQueue()   // 添加结果到已访问集合和队列

  关键数据结构:
  - _queue: 待处理的 frontier 值队列（带深度信息）
  - _visitedDocuments: 已访问的文档（用于去重和最终结果）
  - _visitedFromValues: 已处理的 connectFrom 值（避免重复查询）
  - _cache: 缓存查询结果以优化重复查找

  执行流程:
  1. 评估 startWith 表达式获取起始值
  2. 将起始值加入队列
  3. BFS 循环：从队列取值 → 查询 from 集合 → 匹配的文档加入已访问集合 → 提取 connectFromField 值加入队列
  4. 达到 maxDepth 或队列为空时停止
  5. 返回原文档 + 所有访问到的文档数组

  内存管理:
  - 支持 spill to disk（spill(), spillDuringVisitedUnwinding()）
  - 跟踪内存使用 (_memoryUsageTracker)