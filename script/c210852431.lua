--Red-Eyes Re-Fusion
local s,id=GetID()
function s.initial_effect(c)
    local e1=Fusion.CreateSummonEff({handler=c,fusfilter=aux.FilterBoolFunction(Card.ListsArchetypeAsMaterial,SET_RED_EYES),
        matfilter=s.matfilter,extrafil=s.fextra,extraop=s.shuffle,stage2=s.stage2})
    e1:SetCost(s.cost)
    c:RegisterEffect(e1)
    --Name applies only while actually equipped.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_EQUIP)
    e2:SetCode(EFFECT_CHANGE_CODE)
    e2:SetValue(CARD_REDEYES_B_DRAGON)
    c:RegisterEffect(e2)
    --Exact Inferno Fire Blast activation effect, not its original activation cost.
    local e3=Effect.CreateEffect(c)
    e3:SetCategory(CATEGORY_DAMAGE)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
    e3:SetRange(LOCATION_SZONE)
    e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e3:SetCountLimit(1)
    e3:SetCondition(s.cpcon)
    e3:SetCost(s.cpcost)
    e3:SetTarget(s.cptg)
    e3:SetOperation(s.cpop)
    c:RegisterEffect(e3)
end
s.listed_names={CARD_REDEYES_B_DRAGON,52684508}
s.listed_series={SET_RED_EYES}
function s.matfilter(c,e,tp)
    return c~=e:GetLabelObject() and c:IsControler(tp) and c:IsMonster()
        and c:IsLocation(LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE) and c:IsAbleToDeck()
end
function s.fextra(e,tp,mg,sumtype)
    return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_GRAVE,0,nil,e,tp),s.fcheck
end
function s.fcheck(tp,g,fc,sumtype)
    return g:IsExists(Card.IsSetCard,1,nil,SET_RED_EYES,fc,sumtype,tp)
        and g:FilterCount(function(c) return c:IsControler(tp) and c:IsLocation(LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE) end,nil)==#g
end
function s.costfilter(c,e,tp,eg,ep,ev,re,r,rp)
    if not c:IsMonster() or not c:IsAbleToDeckOrExtraAsCost() then return false end
    local tg=e:GetTarget()
    e:SetLabelObject(c)
    local ok=tg(e,tp,eg,ep,ev,re,r,rp,0)
    e:SetLabelObject(nil)
    return ok
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_GRAVE,0,nil,e,tp,eg,ep,ev,re,r,rp)
    if chk==0 then return #g>0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local sc=g:Select(tp,1,1,nil):GetFirst()
    Duel.SendtoDeck(sc,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.shuffle(e,tc,tp,g)
    local ct=#g
    local hidden=g:Filter(Card.IsFacedown,nil)
    if #hidden>0 then Duel.ConfirmCards(1-tp,hidden) end
    local ok=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
    if ok~=ct or g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)~=ct then return false end
    g:Clear()
end
function s.stage2(e,tc,tp,mg,chk)
    if chk~=1 or not tc or not tc:IsLocation(LOCATION_MZONE) or not tc:IsFaceup() then return end
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    if Duel.Equip(tp,c,tc,true) then
        local el=Effect.CreateEffect(c)
        el:SetType(EFFECT_TYPE_SINGLE)
        el:SetCode(EFFECT_EQUIP_LIMIT)
        el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
        el:SetReset(RESET_EVENT+RESETS_STANDARD)
        el:SetLabelObject(tc)
        el:SetValue(function(e,c) return c==e:GetLabelObject() end)
        c:RegisterEffect(el)
    end
end
function s.cpcon(e,tp)
    return Duel.GetTurnPlayer()==1-tp and e:GetHandler():GetEquipTarget()~=nil
end
function s.copfilter(c) return c:IsCode(52684508) and c:IsAbleToGraveAsCost() end
function s.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.copfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local g=Duel.SelectMatchingCard(tp,s.copfilter,tp,LOCATION_DECK,0,1,1,nil)
    Duel.SendtoGrave(g,REASON_COST)
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsCode(CARD_REDEYES_B_DRAGON) and chkc:IsFaceup() end
    if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(Card.IsCode,CARD_REDEYES_B_DRAGON),tp,LOCATION_MZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local tc=Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsCode,CARD_REDEYES_B_DRAGON),tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,tc:GetBaseAttack())
end
function s.cpop(e,tp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsCode(CARD_REDEYES_B_DRAGON) then
        Duel.Damage(1-tp,tc:GetBaseAttack(),REASON_EFFECT)
    end
end
