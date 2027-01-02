--Inferno Dive Bomb
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCondition(function() return Duel.GetCurrentChain(true)==0 end)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
    local e2=e1:Clone()
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetCondition(function() return Duel.GetCurrentChain(true)>0 end)
    c:RegisterEffect(e2)
end
s.listed_names={CARD_REDEYES_B_DRAGON,19025379,45410988}
s.listed_series={SET_RED_EYES}
function s.thfilter(c)
    return c:IsCode(19025379,45410988) and c:IsAbleToHand()
end
function s.tgfilter(c)
    return c:IsFaceup() and c:IsMonster() and (c:IsSetCard(SET_RED_EYES) or c:IsCode(19025379))
end
function s.redfilter(c)
    return c:IsCode(CARD_REDEYES_B_DRAGON) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.desfilter(c)
    return c:IsFacedown() or not (c:IsSetCard(SET_RED_EYES) or c:IsCode(19025379))
end
function s.eligible(te,tgp,tp)
    return te and tgp~=tp and (te:IsMonsterEffect() or (te:IsSpellTrapEffect() and te:IsHasType(EFFECT_TYPE_ACTIVATE)))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc) end
    if chk==0 then
        local cl=Duel.GetCurrentChain(true)+1
        return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
            and (cl<2 or Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil))
    end
    local cl=Duel.GetCurrentChain()
    e:SetLabel(cl)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    if cl>=2 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
    end
    if cl>=3 then
        local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
        if #g>0 then Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0) end
    end
    if cl>=4 then
        local ng=Group.CreateGroup()
        local dg=Group.CreateGroup()
        for i=1,cl-1 do
            local te,tgp=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
            if s.eligible(te,tgp,tp) and Duel.IsChainNegatable(i) then
                local tc=te:GetHandler()
                ng:AddCard(tc)
                if tc:IsRelateToEffect(te) then dg:AddCard(tc) end
            end
        end
        if #ng>0 then Duel.SetOperationInfo(0,CATEGORY_NEGATE,ng,#ng,0,0) end
        if #dg>0 then Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,dg,#dg,0,0) end
    end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local cl=e:GetLabel()
    local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
    if #g>0 then
        local ct=Duel.IsExistingMatchingCard(s.redfilter,tp,LOCATION_ONFIELD|LOCATION_GRAVE,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) and 2 or 1
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=aux.SelectUnselectGroup(g,e,tp,1,ct,aux.dncheck,1,tp,HINTMSG_ATOHAND)
        if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,sg:Filter(Card.IsLocation,nil,LOCATION_HAND)) end
    end
    if cl>=2 then
        local tc=Duel.GetFirstTarget()
        if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsControler(tp) then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetDescription(3110)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_IMMUNE_EFFECT)
            e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
            e1:SetRange(LOCATION_MZONE)
            e1:SetValue(s.efilter)
            e1:SetReset(RESETS_STANDARD_PHASE_END)
            e1:SetOwnerPlayer(tp)
            tc:RegisterEffect(e1)
            local e2=e1:Clone()
            e2:SetDescription(3000)
            e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
            e2:SetValue(1)
            tc:RegisterEffect(e2)
        end
    end
    if cl>=3 then
        local dg=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
        if #dg>0 then Duel.BreakEffect();Duel.Destroy(dg,REASON_EFFECT) end
    end
    if cl>=4 then
        local dg=Group.CreateGroup()
        for i=1,cl-1 do
            local te,tgp=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
            if s.eligible(te,tgp,tp) and Duel.NegateActivation(i) then
                local tc=te:GetHandler()
                if tc:IsRelateToEffect(te) then tc:CancelToGrave();dg:AddCard(tc) end
            end
        end
        if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
    end
end
function s.efilter(e,re)
    return e:GetOwnerPlayer()~=re:GetHandlerPlayer()
end
