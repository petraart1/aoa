package com.prac.kotlinprac1module5.diary.domain.repository

import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry

interface DiaryRepository {
    suspend fun getAllEntries(): List<DiaryEntry>
    suspend fun saveEntry(entry: DiaryEntry)
    suspend fun deleteEntry(fileName: String)
    suspend fun getEntryByFileName(fileName: String): DiaryEntry?
}
