# 自动化
preview.yml 按登记表生成 CAD 预览 PNG 和网页 STL，PNG 在当前 main 未发生并发修改时提交到仓库；Pages 使用同一次构建结果。生成的 STL 不入库。推送失败时停止，不强推。
