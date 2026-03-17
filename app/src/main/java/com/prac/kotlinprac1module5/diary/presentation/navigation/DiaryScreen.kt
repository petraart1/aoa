package com.prac.kotlinprac1module5.diary.presentation.navigation

sealed class DiaryScreen {
    data object List : DiaryScreen()
    data class Edit(val fileName: String? = null) : DiaryScreen()
}
