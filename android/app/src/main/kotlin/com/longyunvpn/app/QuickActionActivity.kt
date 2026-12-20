package com.longyunvpn.app

import android.app.Activity
import android.os.Bundle
import androidx.core.content.pm.ShortcutManagerCompat
import com.longyunvpn.app.common.GlobalState
import com.longyunvpn.app.common.QuickAction
import com.longyunvpn.app.common.action
import kotlinx.coroutines.launch

class QuickActionActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val action = intent.action
        GlobalState.launch {
            try {
                when (action) {
                    QuickAction.START.action -> ServiceState.handleStartAction()
                    QuickAction.STOP.action -> ServiceState.handleStopAction()
                    QuickAction.TOGGLE.action -> {
                        ShortcutManagerCompat.reportShortcutUsed(this@QuickActionActivity, SHORTCUT_ID)
                        ServiceState.handleToggleAction()
                    }
                }
            } finally {
                runOnUiThread {
                    if (!isFinishing && !isDestroyed) {
                        finish()
                    }
                }
            }
        }
    }

    private companion object {
        const val SHORTCUT_ID = "toggle"
    }
}
