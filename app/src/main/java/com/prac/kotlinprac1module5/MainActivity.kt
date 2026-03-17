package com.prac.kotlinprac1module5

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import com.prac.kotlinprac1module5.diary.di.DiaryContainer
import com.prac.kotlinprac1module5.diary.presentation.navigation.DiaryScreen
import com.prac.kotlinprac1module5.diary.presentation.screens.DiaryEditScreen
import com.prac.kotlinprac1module5.diary.presentation.screens.DiaryListScreen
import com.prac.kotlinprac1module5.diary.presentation.ui.theme.DiaryTheme
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryEditViewModel
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryListViewModel

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            DiaryTheme {
                val currentScreen = remember { mutableStateOf<DiaryScreen>(DiaryScreen.List) }

                val listViewModel: DiaryListViewModel = remember {
                    DiaryContainer.provideDiaryListViewModel(this@MainActivity)
                }

                val editViewModel: DiaryEditViewModel = remember {
                    DiaryContainer.provideDiaryEditViewModel(this@MainActivity)
                }

                when (val screen = currentScreen.value) {
                    is DiaryScreen.List -> {
                        DiaryListScreen(
                            viewModel = listViewModel,
                            onCreateNew = {
                                currentScreen.value = DiaryScreen.Edit()
                            },
                            onEditEntry = { fileName ->
                                currentScreen.value = DiaryScreen.Edit(fileName)
                            }
                        )
                    }

                    is DiaryScreen.Edit -> {
                        DiaryEditScreen(
                            viewModel = editViewModel,
                            fileName = screen.fileName,
                            onBack = {
                                currentScreen.value = DiaryScreen.List
                            },
                            onSave = {
                                listViewModel.addEntryToList(
                                    com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry(
                                        id = System.currentTimeMillis().toString(),
                                        title = editViewModel.state.value.title,
                                        content = editViewModel.state.value.content,
                                        timestamp = System.currentTimeMillis(),
                                        fileName = ""
                                    )
                                )
                                currentScreen.value = DiaryScreen.List
                            }
                        )
                    }
                }
            }
        }
    }
}