package com.prac.kotlinprac1module5.diary.domain.model

data class DiaryEntry(
    val id: String,
    val title: String,
    val content: String,
    val timestamp: Long,
    val fileName: String
)
