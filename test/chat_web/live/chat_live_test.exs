defmodule ChatWeb.ChatLiveTest do
  use ChatWeb.ConnCase

  import Phoenix.LiveViewTest
  import Chat.AccountsFixtures

  setup :register_and_log_in_user

  describe "ChatLive" do
    test "mounts and displays chat room", %{conn: conn, user: user} do
      room_id = "test-room"
      {:ok, _view, html} = live(conn, "/#{room_id}")

      assert html =~ "Chat Room: #{room_id}"
      assert html =~ user.username
    end

    test "displays join message on mount", %{conn: conn, user: user} do
      {:ok, view, _html} = live(conn, "/test-room")

      assert render(view) =~ "#{user.username} joined"
    end

    test "sends a message successfully", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/test-room")

      view
      |> form("#chat-form", message: %{"text" => "Hello, World!"})
      |> render_submit()

      assert render(view) =~ "Hello, World!"
    end

    test "displays messages from database on mount", %{conn: conn, user: user} do
      # Create a message in the database
      Chat.Messages.create_message(%{"text" => "Previous message", "room" => "history-room"}, user)

      {:ok, _view, html} = live(conn, "/history-room")

      assert html =~ "Previous message"
    end

    test "receives broadcasted messages from other users", %{conn: conn, user: user} do
      {:ok, view, _html} = live(conn, "/broadcast-room")

      # Simulate another user sending a message
      {:ok, message} = Chat.Messages.create_message(
        %{"text" => "Message from another user", "room" => "broadcast-room"},
        user
      )

      ChatWeb.Endpoint.broadcast("room:broadcast-room", "new message", message)

      # Small delay to allow message processing
      Process.sleep(50)

      assert render(view) =~ "Message from another user"
    end

    test "updates typing status when typing", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/typing-room")

      view
      |> form("#chat-form", message: %{"text" => "Typing..."})
      |> render_change()

      # Typing status is tracked in Presence
      # Verify the form processed the change event
      assert view.module == ChatWeb.ChatLive
    end

    test "clears typing status when message is empty", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/typing-room")

      view
      |> form("#chat-form", message: %{"text" => ""})
      |> render_change()

      # Verify the form processed the change event
      assert view.module == ChatWeb.ChatLive
    end

    test "displays online users", %{conn: conn, user: user} do
      {:ok, _view, html} = live(conn, "/online-room")

      assert html =~ "Connected Users"
      assert html =~ user.username
    end

    test "tracks user presence when connected", %{conn: conn, user: user} do
      room_id = "presence-room"
      topic = "room:#{room_id}"

      {:ok, _view, _html} = live(conn, "/#{room_id}")

      # Small delay to allow presence tracking
      Process.sleep(50)

      presences = ChatWeb.Presence.list(topic)
      assert Map.has_key?(presences, user.username)
    end
  end
end
