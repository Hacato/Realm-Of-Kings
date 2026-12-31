local s,id=GetID()

function s.initial_effect(c)
    c:EnableReviveLimit()

    -- Fusion material: 3+ Dovakin Fusion monsters (different names implied by normal fusion rules)
    Fusion.AddProcMixRep(c, false, false, s.ffilter, 3, 99)

    -- Contact Fusion (banish cards you control and/or from your GY)
    Fusion.AddContactProc(c, s.contactfil, s.contactop, s.splimit, nil, SUMMON_TYPE_FUSION)

    -- Cannot be targeted or destroyed by card effects
    local e1 = Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e1:SetValue(1)
    c:RegisterEffect(e1)

    local e2 = e1:Clone()
    e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e2:SetValue(1)
    c:RegisterEffect(e2)

    -- Shuffle and draw on Fusion Summon (once per turn)
    local e3 = Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id, 0))
    e3:SetCategory(CATEGORY_TODECK + CATEGORY_DRAW)
    e3:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e3:SetProperty(EFFECT_FLAG_DELAY)
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    e3:SetCountLimit(1, id)
    e3:SetCondition(s.drcon)
    e3:SetTarget(s.drtg)
    e3:SetOperation(s.drop)
    c:RegisterEffect(e3)

    -- Negate and shuffle (can use up to 3 times per turn)
    local e4 = Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id, 1))
    e4:SetCategory(CATEGORY_DISABLE + CATEGORY_TODECK + CATEGORY_DRAW)
    e4:SetType(EFFECT_TYPE_QUICK_O)
    e4:SetCode(EVENT_CHAINING)
    e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP + EFFECT_FLAG_DAMAGE_CAL)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCountLimit(3, {id,1}) -- thrice per turn
    e4:SetCondition(s.negcon)
    e4:SetTarget(s.negtg)
    e4:SetOperation(s.negop)
    c:RegisterEffect(e4)

    -- Double piercing damage
    local e5 = Effect.CreateEffect(c)
    e5:SetType(EFFECT_TYPE_SINGLE)
    e5:SetCode(EFFECT_PIERCE)
    e5:SetValue(DOUBLE_DAMAGE)
    c:RegisterEffect(e5)

    -- Float into another Dovakin Fusion (once per turn)
    local e6 = Effect.CreateEffect(c)
    e6:SetDescription(aux.Stringid(id, 2))
    e6:SetCategory(CATEGORY_SPECIAL_SUMMON + CATEGORY_FUSION_SUMMON)
    e6:SetType(EFFECT_TYPE_SINGLE + EFFECT_TYPE_TRIGGER_O)
    e6:SetProperty(EFFECT_FLAG_DELAY)
    e6:SetCode(EVENT_LEAVE_FIELD)
    e6:SetCountLimit(1, {id,2})
    e6:SetCondition(s.fscon)
    e6:SetCost(s.fscost)
    local params={fusfilter=s.fsfilter,matfilter=s.banishmat,extrafil=s.fextra,extraop=Fusion.BanishMaterial}
    e6:SetTarget(Fusion.SummonEffTG(params))
    e6:SetOperation(Fusion.SummonEffOP(params))
    c:RegisterEffect(e6)
end

s.listed_series = {0x2411} -- Change this to match Dovakin series ID

-- Fusion material filter: must be Dovakin (0x2411) and Fusion-type
function s.ffilter(c,fc,sumtype,tp,sub,mg,sg)
 return c:IsSetCard(0x2411,fc,sumtype,tp) and c:IsType(TYPE_FUSION,fc,sumtype,tp)
  and (not sg or not sg:IsExists(Card.IsCode,1,c,c:GetCode()))
end

-- Contact Fusion filters (your on-field and your GY)
function s.contactfil(tp)
    return Duel.GetMatchingGroup(aux.AND(Card.IsMonster,Card.IsAbleToRemoveAsCost),tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
end

function s.contactop(g, tp)
    Duel.ConfirmCards(1-tp,g:Filter(Card.IsFacedown,nil))
    Duel.Remove(g, POS_FACEUP, REASON_COST + REASON_MATERIAL + REASON_FUSION)
end

function s.splimit(e,se,sp,st)
 return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end
-- Shuffle and draw effect (trigger only if Fusion Summoned)
function s.drcon(e, tp, eg, ep, ev, re, r, rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end

function s.drtg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then
        return Duel.IsPlayerCanDraw(tp, 3) and Duel.IsPlayerCanDraw(1 - tp, 3)
    end
    Duel.SetOperationInfo(0, CATEGORY_TODECK, nil, 0, PLAYER_ALL, LOCATION_GRAVE + LOCATION_REMOVED)
    Duel.SetOperationInfo(0, CATEGORY_DRAW, nil, 0, PLAYER_ALL, 3)
end

function s.drop(e, tp, eg, ep, ev, re, r, rp)
    local g1 = Duel.GetMatchingGroup(Card.IsMonster, tp, LOCATION_GRAVE + LOCATION_REMOVED, 0, nil)
    local g2 = Duel.GetMatchingGroup(Card.IsMonster, tp, 0, LOCATION_GRAVE + LOCATION_REMOVED, nil)
    g1:Merge(g2)
    if #g1 > 0 then
        Duel.SendtoDeck(g1, nil, SEQ_DECKSHUFFLE, REASON_EFFECT)
    end
    Duel.BreakEffect()
    Duel.Draw(tp, 3, REASON_EFFECT)
    Duel.Draw(1 - tp, 3, REASON_EFFECT)
end

-- Negate effect
function s.negcon(e, tp, eg, ep, ev, re, r, rp)
    return rp == 1 - tp and Duel.IsChainDisablable(ev)
end

function s.negtg(e, tp, eg, ep, ev, re, r, rp, chk)
    if chk == 0 then return true end
    Duel.SetOperationInfo(0, CATEGORY_DISABLE, eg, 1, 0, 0)
    local rc = re:GetHandler()
    if rc and rc:IsRelateToEffect(re) and rc:IsAbleToDeck() then
        Duel.SetOperationInfo(0, CATEGORY_TODECK, rc, 1, 0, 0)
        Duel.SetOperationInfo(0, CATEGORY_DRAW, nil, 0, 1 - tp, 1)
    end
end

function s.negop(e, tp, eg, ep, ev, re, r, rp)
    if not Duel.NegateEffect(ev) then return end
    local rc = re:GetHandler()
    if rc and rc:IsRelateToEffect(re) then
        rc:CancelToGrave()
        if Duel.SendtoDeck(rc, nil, SEQ_DECKSHUFFLE, REASON_EFFECT) > 0 then
            Duel.BreakEffect()
            if Duel.IsPlayerCanDraw(1-tp,1) and Duel.SelectYesNo(1-tp,aux.Stringid(id,3)) then Duel.Draw(1-tp,1,REASON_EFFECT) end
        end
    end
end

-- Float effect: if leaves the field by opponent's card effect, banish to Fusion Summon
function s.fscon(e, tp, eg, ep, ev, re, r, rp)
    local c = e:GetHandler()
    return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
        and c:IsReason(REASON_EFFECT) and rp == 1 - tp
end

function s.fsfilter(c)
 return c:IsSetCard(0x2411) and c:IsType(TYPE_FUSION)
end
function s.fscost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return not c:IsLocation(LOCATION_REMOVED) and c:IsAbleToRemoveAsCost() end
 Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.banishmat(c)
 return c:IsMonster() and c:IsLocation(LOCATION_HAND+LOCATION_MZONE) and c:IsAbleToRemove()
end
function s.fextra(e,tp,mg)
 return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE+LOCATION_DECK,0,e:GetHandler())
end
