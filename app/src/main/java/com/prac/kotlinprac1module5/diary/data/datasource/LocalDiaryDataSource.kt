package com.prac.kotlinprac1module5.diary.data.datasource

import android.content.Context
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import java.io.File

class LocalDiaryDataSource(private val context: Context) {

    private val diaryDir: File
        get() = context.filesDir

    fun getAllEntries(): List<DiaryEntry> {
        val files = diaryDir.listFiles() ?: return emptyList()

        return files
            .filter { it.isFile && it.name.endsWith(".txt") }
            .map { file ->
                val content = file.readText()
                val parts = parseFileName(file.name)

                DiaryEntry(
                    id = parts.first,
                    title = parts.second,
                    content = content,
                    timestamp = parts.first.toLongOrNull() ?: 0L,
                    fileName = file.name
                )
            }
            .sortedByDescending { it.timestamp }
    }

    fun saveEntry(fileName: String, content: String) {
        val file = File(diaryDir, fileName)
        file.writeText(content)
    }

    fun deleteEntry(fileName: String) {
        val file = File(diaryDir, fileName)
        if (file.exists()) {
            file.delete()
        }
    }

    fun getEntryContent(fileName: String): String? {
        val file = File(diaryDir, fileName)
        return if (file.exists()) file.readText() else null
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
