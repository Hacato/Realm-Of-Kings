-- YuYuYu - Heroes Never Truly Die
-- scripted by AsahiRei; compatibility correction by Maren Vale
local s,id=GetID()
local SET=0x902
s.listed_series={SET}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetDescription(aux.Stringid(id,0))
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_DESTROYED)
    e:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_CARD_TARGET)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
end
function s.filter(c,e,tp)
    return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
        and c:IsSetCard(SET) and c:IsRitualMonster()
        and (c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup()))
        and (c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 or c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return eg:IsContains(chkc) and s.filter(chkc,e,tp) end
    if chk==0 then return eg:IsExists(s.filter,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=eg:FilterSelect(tp,s.filter,1,1,nil,e,tp)
    Duel.SetTargetCard(g)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE|LOCATION_EXTRA)
end
function s.activate(e,tp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
    local c=e:GetHandler()
    local fid=c:GetFieldID()
    tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1,fid)
    local imm=Effect.CreateEffect(c)
    imm:SetType(EFFECT_TYPE_SINGLE)
    imm:SetCode(EFFECT_IMMUNE_EFFECT)
    imm:SetRange(LOCATION_MZONE)
    imm:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    imm:SetValue(function(e,re) return e:GetOwnerPlayer()~=re:GetOwnerPlayer() end)
    imm:SetOwnerPlayer(tp)
    imm:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
    tc:RegisterEffect(imm,true)
    local ge=Effect.CreateEffect(c)
    ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    ge:SetCode(EVENT_PHASE|PHASE_END)
    ge:SetCountLimit(1)
    ge:SetLabelObject(tc)
    ge:SetLabel(fid)
    ge:SetOperation(function(e)
        local tc=e:GetLabelObject()
        if tc:GetFlagEffectLabel(id)==e:GetLabel() and tc:IsLocation(LOCATION_MZONE) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
    end)
    ge:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(ge,tp)
end
