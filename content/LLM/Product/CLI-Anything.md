---
publish: true
tags:
  - claude-code
---


https://github.com/HKUDS/CLI-Anything
#harness #cli #repl #LLM #claude 

支持给开源项目生成CLI代码工具，技术栈 claude python + click + repl， 通过扫描开源代码为其生成定制化的python工具类和说明文档。本质上还需要这个application本身支持一些文本化的操控接口或者API.

Plugin开发经验：
- 不需要写代码，但要求提供SOP来指导大模型
- HARNESS.md 中给大模型提供详细的SOP，
	- 经常需要提供代码片段或者其他事例，定制规范，减少大模型的幻觉和不确定性
	- 对于大模型经常出现的问题或者错误，需要在SOP的对应步骤中补充提醒
	- 此外项目还专门有## Critical Lessons Learned，## Key Principles， ## Rules 等章节提供整体上的规约
	- 让大模型写UT+IT测试，形成“实现-测试-修改”的闭环，实现自迭代
	- 在写测试代码前，先写TEST.md文档，防止context丢失，导致测试不完备