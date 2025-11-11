defmodule Chat.MessagesTest do
  use Chat.DataCase

  alias Chat.Messages

  describe "messages" do
    alias Chat.Messages.Message
    import Chat.AccountsFixtures

    @valid_attrs %{"text" => "some text", "room" => "test-room"}
    @invalid_attrs %{"text" => nil, "room" => nil}

    test "list_messages/1 returns all messages for a specific room" do
      user = user_fixture()
      {:ok, message} = Messages.create_message(@valid_attrs, user)

      messages = Messages.list_messages("test-room")
      assert length(messages) == 1
      assert hd(messages).text == "some text"
    end

    test "list_messages/1 returns empty list for room with no messages" do
      assert Messages.list_messages("empty-room") == []
    end

    test "create_message/2 with valid data creates a message" do
      user = user_fixture()

      assert {:ok, %Message{} = message} = Messages.create_message(@valid_attrs, user)
      assert message.text == "some text"
      assert message.room == "test-room"
      assert message.user_id == user.id
    end

    test "create_message/2 with invalid data returns error changeset" do
      user = user_fixture()

      assert {:error, %Ecto.Changeset{}} = Messages.create_message(@invalid_attrs, user)
    end

    test "create_message/2 preloads user association" do
      user = user_fixture()

      assert {:ok, %Message{} = message} = Messages.create_message(@valid_attrs, user)
      assert message.user.username == user.username
    end

    test "change_message/1 returns a message changeset" do
      user = user_fixture()
      {:ok, message} = Messages.create_message(@valid_attrs, user)

      assert %Ecto.Changeset{} = Messages.change_message(message)
    end

    test "change_message/2 returns a message changeset with changes" do
      user = user_fixture()
      {:ok, message} = Messages.create_message(@valid_attrs, user)

      changeset = Messages.change_message(message, %{"text" => "updated text"})
      assert changeset.changes.text == "updated text"
    end

    test "system_message/1 creates a system message struct" do
      message = Messages.system_message("User joined")

      assert message.text == "User joined"
      assert message.user == "system"
      assert message.id != nil
    end
  end
end
