package com.prac.kotlinprac1module5.diary.data.repository

import com.prac.kotlinprac1module5.diary.data.datasource.LocalDiaryDataSource
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import com.prac.kotlinprac1module5.diary.domain.repository.DiaryRepository

class DiaryRepositoryImpl(
    private val localDataSource: LocalDiaryDataSource
) : DiaryRepository {

    override suspend fun getAllEntries(): List<DiaryEntry> {
        return localDataSource.getAllEntries()
    }

    override suspend fun saveEntry(entry: DiaryEntry) {
        localDataSource.saveEntry(entry.fileName, entry.content)
    }

    override suspend fun deleteEntry(fileName: String) {
        localDataSource.deleteEntry(fileName)
    }

    override suspend fun getEntryByFileName(fileName: String): DiaryEntry? {
        val content = localDataSource.getEntryContent(fileName) ?: return null
        val parts = parseFileName(fileName)

        return DiaryEntry(
            id = parts.first,
            title = parts.second,
            content = content,
            timestamp = parts.first.toLongOrNull() ?: 0L,
            fileName = fileName
        )
    }

    private fun parseFileName(fileName: String): Pair<String, String> {
        val nameWithoutExt = fileName.removeSuffix(".txt")
        val parts = nameWithoutExt.split("_", limit = 2)

        return if (parts.size == 2) {
            Pair(parts[0], parts[1])
        } else {
            Pair(parts[0], "")
        }
    }
}
