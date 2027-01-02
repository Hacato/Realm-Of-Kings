--A Normal Fusion
local s,id=GetID()
function s.initial_effect(c)
    --Use Normal Monsters from hand/field, optionally banishing from GY.
    local e1=Fusion.CreateSummonEff{handler=c,matfilter=s.normalmat,extrafil=s.normalextra,extraop=s.banishgrave,extratg=s.normaltg,desc=aux.Stringid(id,0)}
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    c:RegisterEffect(e1)
    --Use hand/field/Deck materials for a non-Effect Fusion Monster.
    local e2=Fusion.CreateSummonEff{handler=c,fusfilter=s.non_effect,matfilter=s.handfieldmat,extrafil=s.deckextra,extraop=s.deckop,extratg=s.decktg,desc=aux.Stringid(id,1)}
    e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    c:RegisterEffect(e2)
end
function s.handfieldmat(c,e,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_ONFIELD) and c:IsAbleToGrave()
end
function s.normalmat(c,e,tp)
    return s.handfieldmat(c,e,tp) and c:IsType(TYPE_NORMAL)
end
function s.gravemat(c)
    return c:IsType(TYPE_NORMAL) and c:IsAbleToRemove()
end
function s.normalgroup(tp,sg,fc)
    return not sg:IsExists(function(c)
        return not c:IsControler(tp) or not c:IsType(TYPE_NORMAL)
            or not c:IsLocation(LOCATION_HAND|LOCATION_ONFIELD|LOCATION_GRAVE)
    end,1,nil)
end
function s.normalextra(e,tp,mg)
    if Duel.IsPlayerAffectedByEffect(tp,CARD_SPIRIT_ELIMINATION) then
        return Group.CreateGroup(),s.normalgroup
    end
    return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(aux.NecroValleyFilter(s.gravemat)),tp,LOCATION_GRAVE,0,nil),s.normalgroup
end
function s.banishgrave(e,tc,tp,sg)
    local g=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
    if #g>0 then
        if Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)~=#g
            or g:FilterCount(function(c) return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() end,nil)~=#g then return false end
        sg:Sub(g)
    end
end
function s.normaltg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_GRAVE)
end
function s.non_effect(c)
    return c:IsType(TYPE_FUSION) and not c:IsType(TYPE_EFFECT)
end
function s.deckgroup(tp,sg,fc)
    return not sg:IsExists(function(c)
        return not c:IsControler(tp) or not c:IsLocation(LOCATION_HAND|LOCATION_ONFIELD|LOCATION_DECK)
    end,1,nil)
end
function s.deckextra(e,tp,mg)
    return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToGrave),tp,LOCATION_DECK,0,nil),s.deckgroup
end
function s.decktg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_DECK)
end
function s.was_sent_deck_effect(c,e)
    return c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_DECK)
        and c:IsReason(REASON_FUSION)
        and c:IsReason(REASON_MATERIAL) and c:IsReason(REASON_EFFECT) and c:GetReasonEffect()==e
end
function s.deckop(e,tc,tp,sg)
    -- Snapshot each deck material's actual type before the move (e.g. Gemini).
    local sent=sg:Filter(function(c) return c:IsLocation(LOCATION_DECK) and c:IsType(TYPE_EFFECT) end,nil)
    Duel.SendtoGrave(sg:AddMaximumCheck(),REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
    sg:Clear()
    sent:Match(s.was_sent_deck_effect,nil,e)
    if #sent<2 then return end
    local names={}
    for sc in sent:Iter() do
        for _,code in ipairs({sc:GetCode()}) do names[code]=true end
    end
    for code in pairs(names) do
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        e1:SetTargetRange(1,0)
        e1:SetTarget(s.sumlimit)
        e1:SetLabel(code)
        e1:SetReset(RESET_PHASE|PHASE_END)
        Duel.RegisterEffect(e1,tp)
        local e2=e1:Clone()
        e2:SetCode(EFFECT_CANNOT_ACTIVATE)
        e2:SetValue(s.aclimit)
        Duel.RegisterEffect(e2,tp)
    end
end
function s.sumlimit(e,c)
    return c:IsType(TYPE_EFFECT) and c:IsCode(e:GetLabel())
end
function s.aclimit(e,re,tp)
    return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsCode(e:GetLabel())
end
