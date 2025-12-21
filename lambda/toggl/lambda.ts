import { Handler } from "aws-lambda";

interface SoracomButtonPayload {
  clickType: number;
  clickTypeName: "SINGLE" | "DOUBLE" | "LONG";
  batteryLevel: number;
  binaryParserEnabled: boolean;
  $metadata?: {
    locationQueryResult?: string;
    location?: {
      lat: number;
      lon: number;
    };
  };
}


interface TogglTimeEntry {
  created_with: string;
  description: string;
  tags: string[];
  billable: boolean;
  workspace_id: number;
  project_id: number;
  duration: number;
  start: string;
  stop: null;
}

const getAuthHeader = (): string => {
  const apiToken = process.env.TOGGL_API_TOKEN;
  if (!apiToken) {
    throw new Error("TOGGL_API_TOKEN must be set");
  }
  return `Basic ${Buffer.from(`${apiToken}:api_token`).toString("base64")}`;
};

const sendSlackNotification = async (message: string): Promise<void> => {
  const webhookUrl = process.env.SLACK_WEBHOOK_URL;
  if (!webhookUrl) {
    console.warn("SLACK_WEBHOOK_URL not set, skipping Slack notification");
    return;
  }

  try {
    const response = await fetch(webhookUrl, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ text: message }),
    });

    if (!response.ok) {
      console.error(`Failed to send Slack notification: ${response.status}`);
    }
  } catch (error) {
    console.error("Error sending Slack notification:", error);
  }
};

const getCurrentTimeEntry = async (): Promise<any> => {
  const getCurrentResponse = await fetch(
    "https://api.track.toggl.com/api/v9/me/time_entries/current",
    {
      method: "GET",
      headers: {
        "Content-Type": "application/json",
        Authorization: getAuthHeader(),
      },
    }
  );

  if (!getCurrentResponse.ok) {
    const errorText = await getCurrentResponse.text();
    throw new Error(
      `Toggl API error (get current): ${getCurrentResponse.status} ${getCurrentResponse.statusText} - ${errorText}`
    );
  }

  return await getCurrentResponse.json();
};

const createTogglTimeEntry = async (tags: string[], projectId: string): Promise<void> => {
  const workspaceId = process.env.TOGGL_WORKSPACE_ID;

  if (!workspaceId) {
    throw new Error("TOGGL_WORKSPACE_ID must be set");
  }

  const now = new Date().toISOString();
  const timeEntry: TogglTimeEntry = {
    created_with: "Soracom Button",
    description: "Button pressed",
    tags,
    billable: false,
    workspace_id: parseInt(workspaceId, 10),
    project_id: parseInt(projectId, 10),
    duration: -1,
    start: now,
    stop: null,
  };

  const response = await fetch(
    `https://api.track.toggl.com/api/v9/workspaces/${workspaceId}/time_entries`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: getAuthHeader(),
      },
      body: JSON.stringify(timeEntry),
    }
  );

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(
      `Toggl API error: ${response.status} ${response.statusText} - ${errorText}`
    );
  }

  const result = await response.json();
  console.log("Time entry created:", result);
};

const stopCurrentTimeEntry = async (): Promise<void> => {
  const workspaceId = process.env.TOGGL_WORKSPACE_ID;

  if (!workspaceId) {
    throw new Error("TOGGL_WORKSPACE_ID must be set");
  }

  const currentEntry = await getCurrentTimeEntry();

  if (!currentEntry || !currentEntry.id) {
    console.log("No time entry is currently running");
    return;
  }

  console.log("Stopping time entry:", currentEntry.id);

  // Stop the current time entry
  const stopResponse = await fetch(
    `https://api.track.toggl.com/api/v9/workspaces/${workspaceId}/time_entries/${currentEntry.id}/stop`,
    {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        Authorization: getAuthHeader(),
      },
    }
  );

  if (!stopResponse.ok) {
    const errorText = await stopResponse.text();
    throw new Error(
      `Toggl API error (stop): ${stopResponse.status} ${stopResponse.statusText} - ${errorText}`
    );
  }

  const result = await stopResponse.json();
  console.log("Time entry stopped:", result);
};

export const handler: Handler<SoracomButtonPayload> = async (event) => {
  console.log("Received event:", JSON.stringify(event, null, 2));

  try {
    const payload = event;

    switch (payload.clickTypeName) {
      case "SINGLE": {
        // Check if there's already a running time entry
        const currentEntry = await getCurrentTimeEntry();
        if (currentEntry && currentEntry.id) {
          console.log("Time entry already running, skipping creation");
          return {
            statusCode: 200,
            body: JSON.stringify({
              message: "Time entry already running, no action taken",
              clickType: payload.clickTypeName,
              currentEntry: currentEntry.id,
            }),
          };
        }

        const tags = ["Study", "English"];
        const projectId = process.env.TOGGL_PROJECT_ID_STUDY;
        if (!projectId) {
          throw new Error("TOGGL_PROJECT_ID_STUDY must be set");
        }
        await createTogglTimeEntry(tags, projectId);
        return {
          statusCode: 200,
          body: JSON.stringify({
            message: "Time entry created successfully",
            clickType: payload.clickTypeName,
            tags,
          }),
        };
      }
      case "DOUBLE": {
        // Check if there's already a running time entry
        const currentEntry = await getCurrentTimeEntry();
        if (currentEntry && currentEntry.id) {
          console.log("Time entry already running, skipping creation");
          return {
            statusCode: 200,
            body: JSON.stringify({
              message: "Time entry already running, no action taken",
              clickType: payload.clickTypeName,
              currentEntry: currentEntry.id,
            }),
          };
        }

        const tags = ["Work"];
        const projectId = process.env.TOGGL_PROJECT_ID_WORK;
        if (!projectId) {
          throw new Error("TOGGL_PROJECT_ID_WORK must be set");
        }
        await createTogglTimeEntry(tags, projectId);
        return {
          statusCode: 200,
          body: JSON.stringify({
            message: "Time entry created successfully",
            clickType: payload.clickTypeName,
            tags,
          }),
        };
      }
      case "LONG":
        await stopCurrentTimeEntry();
        return {
          statusCode: 200,
          body: JSON.stringify({
            message: "Time entry stopped successfully",
            clickType: payload.clickTypeName,
          }),
        };
      default:
        console.log(`Unknown click type: ${payload.clickTypeName}`);
        return {
          statusCode: 400,
          body: JSON.stringify({ error: "Unknown click type" }),
        };
    }
  } catch (error) {
    console.error("Error:", error);
    const errorMessage = error instanceof Error ? error.message : String(error);

    // Determine which timer URL to send based on click type
    let timerUrl = "";
    if (event.clickTypeName === "SINGLE") {
      timerUrl = process.env.TOGGL_TIMER_URL_STUDY || "";
    } else if (event.clickTypeName === "DOUBLE") {
      timerUrl = process.env.TOGGL_TIMER_URL_WORK || "";
    }

    // Get mention user ID
    const mentionUserId = process.env.SLACK_MENTION_USER_ID;
    const mention = mentionUserId ? `<@${mentionUserId}> ` : "";

    // Send Slack notification on error
    const notificationMessage =
      `${mention}🚨 Toggl IoT Button Error\n` +
      `Click Type: ${event.clickTypeName}\n` +
      `Error: ${errorMessage}\n` +
      (timerUrl ? `\n手動で開始: ${timerUrl}` : "");

    await sendSlackNotification(notificationMessage);

    return {
      statusCode: 500,
      body: JSON.stringify({
        error: "Failed to process request",
        details: errorMessage,
      }),
    };
  }
};
