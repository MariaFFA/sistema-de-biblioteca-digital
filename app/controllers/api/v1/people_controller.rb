class Api::V1::PeopleController < Api::V1::BaseController
    def create
        @person = Person.new(person_params)

        if @person.save
        render json: @person, status: :created
        else
        render json: { errors: @person.errors.full_messages },
                status: :unprocessable_entity
        end
    end
    def index
        @people = Person.order(:nome)
        render json: @people.select(:id, :nome)
    end

    private

    def person_params
        params.require(:person).permit(:nome, :data_nascimento)
    end
end
