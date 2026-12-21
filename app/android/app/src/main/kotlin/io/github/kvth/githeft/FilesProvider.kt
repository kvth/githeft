package io.github.kvth.githeft

import androidx.core.content.FileProvider

/**
 * Hands copies of notebook files to other apps (MainActivity.openFile). A
 * class of its own, so it cannot clash with a plugin's FileProvider.
 */
class FilesProvider : FileProvider()
