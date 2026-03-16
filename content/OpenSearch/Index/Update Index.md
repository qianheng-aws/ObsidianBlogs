Update partially:
```
POST movies/_update/${doc_id}?if_seq_no=${id}&if_primary_term=${id}
```

Update completely:
```
PUT movies/_doc/${doc_id}
```
