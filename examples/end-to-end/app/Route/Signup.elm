module Route.Signup exposing (ActionData, Data, Model, Msg, StaticData, route)

import BackendTask exposing (BackendTask)
import ErrorPage exposing (ErrorPage)
import FatalError exposing (FatalError)
import Form
import Form.Field as Field
import Form.FieldView
import Form.Handler
import Form.Validation as Validation
import Head
import Html
import Html.Styled
import Pages.Form
import PagesMsg exposing (PagesMsg)
import RouteBuilder exposing (App, StatelessRoute)
import Server.Request as Request exposing (Request)
import Server.Response
import Shared
import View exposing (View)


type alias Model =
    {}


type alias Msg =
    ()


type alias RouteParams =
    {}


type alias ActionData =
    { email : String
    , plan : String
    , formResponse : Form.ServerResponse String
    }


type alias StaticData =
    ()


type alias Data =
    {}


form : Form.HtmlForm String String String (PagesMsg Msg)
form =
    Form.form
        (\email ->
            { combine = Validation.succeed identity |> Validation.andMap email
            , view =
                \formState ->
                    [ Html.label []
                        [ Html.text "Email "
                        , email |> Form.FieldView.input []
                        ]
                    , Html.button [] [ Html.text "Sign up" ]
                    ]
            }
        )
        |> Form.field "email" (Field.text |> Field.required "Required")


route : StatelessRoute RouteParams Data ActionData
route =
    RouteBuilder.serverRender
        { head = head
        , data = data
        , action = action
        }
        |> RouteBuilder.buildNoState { view = view }


data : RouteParams -> Request -> BackendTask FatalError (Server.Response.Response Data ErrorPage)
data routeParams request =
    Data
        |> Server.Response.render
        |> BackendTask.succeed


action : RouteParams -> Request -> BackendTask FatalError (Server.Response.Response ActionData ErrorPage)
action routeParams request =
    case request |> Request.formData (form |> Form.Handler.init identity) of
        Nothing ->
            "Expected form submission." |> FatalError.fromString |> BackendTask.fail

        Just ( formResponse, emailResult ) ->
            ActionData
                (emailResult |> Form.toResult |> Result.withDefault "")
                (Request.queryParam "plan" request |> Maybe.withDefault "free")
                formResponse
                |> Server.Response.render
                |> BackendTask.succeed


head :
    App Data ActionData RouteParams
    -> List Head.Tag
head static =
    []


view :
    App Data ActionData RouteParams
    -> Shared.Model
    -> View (PagesMsg Msg)
view app shared =
    { title = "Sign up"
    , body =
        [ app.action
            |> Maybe.map
                (\signedUp ->
                    Html.p [] [ Html.text ("Thanks, you're signed up for the " ++ signedUp.plan ++ " plan.") ]
                )
            |> Maybe.withDefault (Html.p [] [])
        , form
            |> Pages.Form.renderHtml []
                (Form.options "signup-form"
                    |> Form.withInput ""
                    |> Form.withServerResponse (app.action |> Maybe.map .formResponse)
                )
                app
        ]
            |> List.map Html.Styled.fromUnstyled
    }
